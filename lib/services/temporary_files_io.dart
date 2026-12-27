import 'dart:io';

Future<void> deleteTemporaryFile(String path) async {
  try {
    await File(path).delete();
  } on FileSystemException {
    // the system cleans up its cache itself
  }
}
