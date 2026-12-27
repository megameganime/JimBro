import 'dart:convert';
import 'dart:typed_data';

/// Writes [rows] as a file for spreadsheets.
Uint8List writeCsv(List<List<Object?>> rows) {
  final text = [for (final row in rows) row.map(_cell).join(',')].join('\r\n');
  // Excel only reads letters like é right when the file starts with this mark
  return utf8.encode('\uFEFF$text\r\n');
}

String _cell(Object? value) {
  final text = '${value ?? ''}';
  return text.contains(RegExp('[",\r\n]')) ? '"${text.replaceAll('"', '""')}"' : text;
}
