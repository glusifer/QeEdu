import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class FilePickerService {
  /// Picks a pack, a CSV file or a zip with one in it, and returns its
  /// absolute path.
  Future<String?> pickPackFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['csv', 'zip'],
      allowMultiple: false,
    );

    if (result != null && result.files.isNotEmpty) {
      return result.files.first.path;
    }
    return null;
  }

  /// Picks a picture or a video from the phone.
  Future<File?> pickMedia() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.media);
    final path = result?.files.firstOrNull?.path;
    return path == null ? null : File(path);
  }

  /// Android hands over a copy of the picked file. A pack with videos is too
  /// large to leave lying around until the system needs the space.
  Future<void> forgetPicked() async {
    try {
      await FilePicker.platform.clearTemporaryFiles();
    } catch (_) {
      // Android clears that folder too, when space runs low.
    }
  }
}

final filePickerProvider = Provider<FilePickerService>((ref) {
  return FilePickerService();
});
