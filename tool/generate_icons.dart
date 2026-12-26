// Draws the app icons of every platform from the logo in lib/widgets/logo.dart.
// Run it after changing the logo:
//
//   flutter test tool/generate_icons.dart
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/widgets/logo.dart';

const _rounded = LogoPainter();
const _square = LogoPainter(corners: 0, scale: 0.92); // iOS rounds the corners itself
const _maskable = LogoPainter(corners: 0, scale: 0.74); // the system may cut off the edges
const _foreground = LogoPainter(corners: null, scale: 0.66);
const _notification = LogoPainter(corners: null, scale: 1.2, color: Colors.white); // Android only uses its shape

const _androidDensities = {'mdpi': 1.0, 'hdpi': 1.5, 'xhdpi': 2.0, 'xxhdpi': 3.0, 'xxxhdpi': 4.0};

void main() {
  testWidgets('generate icons', (tester) async {
    await tester.runAsync(() async {
      const res = 'android/app/src/main/res';
      for (final MapEntry(key: density, value: scale) in _androidDensities.entries) {
        await _writePng('$res/mipmap-$density/ic_launcher.png', _rounded, (48 * scale).round());
        await _writePng('$res/mipmap-$density/ic_launcher_foreground.png', _foreground, (108 * scale).round());
        await _writePng('$res/drawable-$density/ic_notification.png', _notification, (24 * scale).round());
      }

      const ios = 'ios/Runner/Assets.xcassets/AppIcon.appiconset';
      final images = jsonDecode(File('$ios/Contents.json').readAsStringSync())['images'] as List;
      for (final image in images.cast<Map<String, dynamic>>()) {
        final points = double.parse((image['size'] as String).split('x').first);
        final scale = int.parse((image['scale'] as String).replaceAll('x', ''));
        await _writePng('$ios/${image['filename']}', _square, (points * scale).round(), opaque: true);
      }

      await _writePng('web/favicon.png', _rounded, 48);
      await _writePng('web/icons/apple-touch-icon.png', _square, 180, opaque: true);
      for (final size in const [192, 512]) {
        await _writePng('web/icons/Icon-$size.png', _rounded, size);
        await _writePng('web/icons/Icon-maskable-$size.png', _maskable, size, opaque: true);
      }

      await _writeIco('windows/runner/resources/app_icon.ico', const [16, 20, 24, 32, 40, 48, 64, 128, 256]);

      // the window icon on Linux and the picture in the readme
      await _writePng('assets/logo.png', _rounded, 256);
    });
  });
}

Future<ui.Image> _draw(LogoPainter painter, int size) {
  final recorder = ui.PictureRecorder();
  painter.paint(Canvas(recorder), Size.square(size.toDouble()));
  return recorder.endRecording().toImage(size, size);
}

Future<Uint8List> _pixels(LogoPainter painter, int size) async =>
    (await (await _draw(painter, size)).toByteData(format: ui.ImageByteFormat.rawStraightRgba))!.buffer.asUint8List();

/// Writes a PNG. App stores refuse icons that could be transparent, so [opaque] leaves out
/// the alpha channel.
Future<void> _writePng(String path, LogoPainter painter, int size, {bool opaque = false}) async {
  final file = File(path)..parent.createSync(recursive: true);
  file.writeAsBytesSync(_png(await _pixels(painter, size), size, opaque: opaque));
}

Uint8List _png(Uint8List rgba, int size, {required bool opaque}) {
  final rows = BytesBuilder();
  for (var y = 0; y < size; y++) {
    rows.addByte(0); // no filter
    for (var x = 0; x < size; x++) {
      final i = (y * size + x) * 4;
      rows.add(rgba.sublist(i, i + (opaque ? 3 : 4)));
    }
  }
  final png = BytesBuilder()..add(const [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]);
  void chunk(String type, List<int> data) {
    final content = [...ascii.encode(type), ...data];
    png
      ..add(_uint32(data.length, Endian.big))
      ..add(content)
      ..add(_uint32(_crc32(content), Endian.big));
  }

  chunk('IHDR', [..._uint32(size, Endian.big), ..._uint32(size, Endian.big), 8, opaque ? 2 : 6, 0, 0, 0]);
  chunk('IDAT', ZLibCodec(level: 9).encode(rows.toBytes()));
  chunk('IEND', const []);
  return png.toBytes();
}

int _crc32(List<int> bytes) {
  var crc = 0xFFFFFFFF;
  for (final byte in bytes) {
    crc ^= byte;
    for (var i = 0; i < 8; i++) {
      crc = crc.isOdd ? (crc >> 1) ^ 0xEDB88320 : crc >> 1;
    }
  }
  return crc ^ 0xFFFFFFFF;
}

Uint8List _uint32(int value, Endian endian) => (ByteData(4)..setUint32(0, value, endian)).buffer.asUint8List();

Uint8List _uint16(int value) => (ByteData(2)..setUint16(0, value, Endian.little)).buffer.asUint8List();

/// Writes an icon file with a bitmap for every size, and a PNG for the largest one.
Future<void> _writeIco(String path, List<int> sizes) async {
  final images = <Uint8List>[];
  for (final size in sizes) {
    final rgba = await _pixels(_rounded, size);
    images.add(size >= 256 ? _png(rgba, size, opaque: false) : _bitmap(rgba, size));
  }
  final ico = BytesBuilder()
    ..add(_uint16(0))
    ..add(_uint16(1))
    ..add(_uint16(sizes.length));
  var offset = 6 + 16 * sizes.length;
  for (final (i, size) in sizes.indexed) {
    ico
      ..add([size % 256, size % 256, 0, 0]) // 0 stands for 256
      ..add(_uint16(1))
      ..add(_uint16(32))
      ..add(_uint32(images[i].length, Endian.little))
      ..add(_uint32(offset, Endian.little));
    offset += images[i].length;
  }
  images.forEach(ico.add);
  File(path).writeAsBytesSync(ico.toBytes());
}

/// The bitmap format of icon files: rows from bottom to top, followed by an unused mask.
Uint8List _bitmap(Uint8List rgba, int size) {
  final bitmap = BytesBuilder();
  for (final value in [40, size, size * 2]) {
    bitmap.add(_uint32(value, Endian.little));
  }
  bitmap
    ..add(_uint16(1))
    ..add(_uint16(32));
  for (final value in [0, size * size * 4, 0, 0, 0, 0]) {
    bitmap.add(_uint32(value, Endian.little));
  }
  for (var y = size - 1; y >= 0; y--) {
    for (var x = 0; x < size; x++) {
      final i = (y * size + x) * 4;
      bitmap.add([rgba[i + 2], rgba[i + 1], rgba[i], rgba[i + 3]]);
    }
  }
  bitmap.add(Uint8List((size + 31) ~/ 32 * 4 * size));
  return bitmap.toBytes();
}
