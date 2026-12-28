import 'dart:io';

import 'package:android_file_picker/android_file_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:jim_bro/services/backup_folder.dart';

class DeviceFolder extends BackupFolder {
  const DeviceFolder();

  /// Android only lets apps use folders through the system.
  static const _android = MethodChannel('jim_bro/backups');

  @override
  bool get isSupported => Platform.isAndroid || Platform.isWindows || Platform.isLinux;

  @override
  Future<({String location, String name})?> choose() async {
    final uri = await FilePicker.pickDirectory(
      androidOptions: const FilePickerAndroidOptions(
        safOptions: AndroidSAFOptions(grant: AndroidSAFGrant.lifetime, accessMode: AndroidSAFAccessMode.readWrite),
      ),
    );
    if (uri == null) return null;
    if (!Platform.isAndroid) {
      final folder = uri.toFilePath();
      return (location: folder, name: uri.pathSegments.where((part) => part.isNotEmpty).lastOrNull ?? folder);
    }
    final name = await _android.invokeMethod<String>('name', {'folder': '$uri'});
    return (location: '$uri', name: name ?? 'Folder');
  }

  static String _join(String folder, String name) => '$folder${Platform.pathSeparator}$name';

  @override
  Future<List<String>> list(String location) async => Platform.isAndroid
      ? await _android.invokeListMethod<String>('list', {'folder': location}) ?? const []
      : [await for (final file in Directory(location).list()) if (file is File) file.uri.pathSegments.last];

  @override
  Future<void> write(String location, String name, Uint8List bytes) async {
    if (Platform.isAndroid) return _android.invokeMethod('write', {'folder': location, 'name': name, 'bytes': bytes});
    // under another name until it's complete
    final file = File(_join(location, '$name.part'));
    try {
      await file.writeAsBytes(bytes, flush: true);
      await file.rename(_join(location, name));
    } catch (_) {
      if (await file.exists()) await file.delete();
      rethrow;
    }
  }

  @override
  Future<void> delete(String location, String name) => Platform.isAndroid
      ? _android.invokeMethod('delete', {'folder': location, 'name': name})
      : File(_join(location, name)).delete();

  @override
  Future<void> leave(String location) async {
    if (Platform.isAndroid) await _android.invokeMethod<void>('leave', {'folder': location});
  }

  @override
  Future<void> keepData() async {}
}
