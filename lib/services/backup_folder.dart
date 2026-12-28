import 'dart:typed_data';

import 'package:jim_bro/services/backup_folder_io.dart' if (dart.library.js_interop) 'package:jim_bro/services/backup_folder_web.dart';

/// A folder the app can save files in without asking each time.
abstract class BackupFolder {
  const BackupFolder();

  static BackupFolder instance = const DeviceFolder();

  /// Browsers and iPhones don't have such folders.
  bool get isSupported;

  /// Lets the user choose one. Null if they cancel.
  Future<({String location, String name})?> choose();

  /// The names of the files in the folder at [location].
  Future<List<String>> list(String location);

  /// Saves a file, replacing one with the same name. Throws when that doesn't work.
  Future<void> write(String location, String name, Uint8List bytes);

  Future<void> delete(String location, String name);

  /// Gives back the access to a folder that isn't used anymore.
  Future<void> leave(String location);

  /// Asks the browser not to delete the data when it needs space.
  Future<void> keepData();
}
