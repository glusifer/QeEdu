import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class FilePickerService {
  /// Picks a CSV file and returns its absolute path.
  Future<String?> pickCsvFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['csv'],
      allowMultiple: false,
    );

    if (result != null && result.files.isNotEmpty) {
      return result.files.first.path;
    }
    return null;
  }

  /// Reads a file as string.
  Future<String> readFileAsString(String path) async {
    final file = File(path);
    return await file.readAsString();
  }
}

final filePickerProvider = Provider<FilePickerService>((ref) {
  return FilePickerService();
});
