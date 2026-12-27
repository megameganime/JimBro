import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

/// Saves and opens files where the user wants, on every platform.
class Files {
  static Files instance = Files();

  /// Lets the user save [bytes] as a file. Returns false if they cancel.
  Future<bool> save(String name, Uint8List bytes, {required String mimeType}) async =>
      await FilePicker.saveFile(fileName: name, bytes: bytes, mimeType: mimeType) != null;

  /// Lets the user choose a file. Returns null if they cancel. It isn't limited to a type, because
  /// phones don't know the type of every backup.
  Future<Uint8List?> open() async => (await FilePicker.pickFile())?.xFile.readAsBytes();
}
