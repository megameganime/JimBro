import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

Future<Uint8List?> readDatabaseFile(String name) async {
  final file = File('${(await getApplicationSupportDirectory()).path}/$name.sqlite');
  return await file.exists() ? file.readAsBytes() : null;
}
