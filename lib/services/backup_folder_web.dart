import 'dart:js_interop';
import 'dart:typed_data';

import 'package:jim_bro/services/backup_folder.dart';
import 'package:web/web.dart' as web;

class DeviceFolder extends BackupFolder {
  const DeviceFolder();

  @override
  bool get isSupported => false;

  @override
  Future<({String location, String name})?> choose() async => null;

  @override
  Future<List<String>> list(String location) async => const [];

  @override
  Future<void> write(String location, String name, Uint8List bytes) async => throw UnsupportedError('No folders');

  @override
  Future<void> delete(String location, String name) async {}

  @override
  Future<void> leave(String location) async {}

  @override
  Future<void> keepData() async {
    final storage = web.window.navigator.storage;
    if (!(await storage.persisted().toDart).toDart) await storage.persist().toDart;
  }
}
