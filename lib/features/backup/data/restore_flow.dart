import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/db/qe_database.dart';
import '../../../core/utils/clock.dart';

class RestoreException implements Exception {
  final String message;
  RestoreException(this.message);
  @override
  String toString() => message;
}

class RestoreFlow {
  /// Prompts the user to pick a backup file and attempts to restore it.
  /// Throws [RestoreException] if validation fails.
  /// Needs the current [QeDatabase] to check schema versions and close it.
  static Future<bool> pickAndRestore(QeDatabase currentDb, Clock clock) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['qebackup'],
    );

    if (result == null || result.files.single.path == null) {
      return false; // User canceled
    }

    final backupFile = File(result.files.single.path!);
    return await executeRestore(backupFile, currentDb, clock);
  }

  /// Extracts the archive to a temp directory, validates it,
  /// safely swaps the DB, applies settings, and returns true on success.
  static Future<bool> executeRestore(
    File backupFile,
    QeDatabase currentDb,
    Clock clock,
  ) async {
    final tempDir = await getTemporaryDirectory();
    final restoreId = clock.now().millisecondsSinceEpoch;
    final workDir = Directory(p.join(tempDir.path, 'restore_$restoreId'));
    await workDir.create();

    File? originalDbFile;
    File? preRestoreDbFile;

    try {
      // 1. Extract ZIP
      final archive = ZipDecoder().decodeBytes(await backupFile.readAsBytes());
      for (final file in archive) {
        final filename = file.name;
        if (file.isFile) {
          final outPath = p.join(workDir.path, filename);
          final outFile = File(outPath);
          await outFile.create(recursive: true);
          await outFile.writeAsBytes(file.content as List<int>);
        }
      }

      // 2. Validate Manifest
      final manifestFile = File(p.join(workDir.path, 'manifest.json'));
      if (!await manifestFile.exists()) {
        throw RestoreException('Invalid backup format: Missing manifest.json');
      }

      final manifestData =
          jsonDecode(await manifestFile.readAsString()) as Map<String, dynamic>;
      if (manifestData['format'] != 1) {
        throw RestoreException(
          'Unsupported backup format version: ${manifestData['format']}',
        );
      }

      final backupSchema = manifestData['schemaVersion'] as int?;
      if (backupSchema == null) {
        throw RestoreException('Invalid backup format: Missing schemaVersion');
      }

      if (backupSchema > currentDb.schemaVersion) {
        throw RestoreException(
          'This backup was created with a newer version of the app. '
          'Please update the app before restoring.',
        );
      }

      // 3. Atomically replace database
      final appDocDir = await getApplicationDocumentsDirectory();
      originalDbFile = File(p.join(appDocDir.path, qeDatabaseFileName));

      // Close the current DB before touching files
      await currentDb.close();

      if (await originalDbFile.exists()) {
        preRestoreDbFile = File('${originalDbFile.path}.pre_restore');
        await originalDbFile.rename(preRestoreDbFile.path);
      }

      // Move extracted DB into place
      final extractedDbFile = File(p.join(workDir.path, 'data.db'));
      if (!await extractedDbFile.exists()) {
        throw RestoreException('Invalid backup format: Missing data.db');
      }

      await extractedDbFile.copy(originalDbFile.path);

      // 4. Restore Settings
      final settingsFile = File(p.join(workDir.path, 'settings.json'));
      if (await settingsFile.exists()) {
        final settingsData =
            jsonDecode(await settingsFile.readAsString())
                as Map<String, dynamic>;
        final prefs = await SharedPreferences.getInstance();
        await prefs.clear();
        for (final entry in settingsData.entries) {
          final val = entry.value;
          if (val is String) {
            await prefs.setString(entry.key, val);
          } else if (val is int) {
            await prefs.setInt(entry.key, val);
          } else if (val is double) {
            await prefs.setDouble(entry.key, val);
          } else if (val is bool) {
            await prefs.setBool(entry.key, val);
          } else if (val is List) {
            await prefs.setStringList(
              entry.key,
              val.map((e) => e.toString()).toList(),
            );
          }
        }
      }

      // Success! The caller should now trigger an app restart or provider reset.
      // E.g., showing a dialog "Restore successful, please restart the app".

      // Cleanup pre_restore since we succeeded
      if (preRestoreDbFile != null && await preRestoreDbFile.exists()) {
        await preRestoreDbFile.delete();
      }

      return true;
    } catch (e) {
      // Rollback DB if possible
      if (preRestoreDbFile != null &&
          await preRestoreDbFile.exists() &&
          originalDbFile != null) {
        if (await originalDbFile.exists()) {
          await originalDbFile.delete();
        }
        await preRestoreDbFile.rename(originalDbFile.path);
      }

      if (e is RestoreException) {
        rethrow;
      } else {
        throw RestoreException('Restore failed: $e');
      }
    } finally {
      if (await workDir.exists()) {
        await workDir.delete(recursive: true);
      }
    }
  }
}
