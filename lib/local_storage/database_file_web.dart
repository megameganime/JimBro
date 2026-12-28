import 'dart:typed_data';

import 'package:drift/wasm.dart';

Future<Uint8List?> readDatabaseFile(String name) async {
  final browser = await WasmDatabase.probe(
    sqlite3Uri: Uri.parse('sqlite3.wasm'),
    driftWorkerUri: Uri.parse('drift_worker.js'),
    databaseName: name,
  );
  final database = browser.existingDatabases.where((database) => database.$2 == name).firstOrNull;
  return database == null ? null : browser.exportDatabase(database);
}
