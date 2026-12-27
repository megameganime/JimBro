import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/logic/csv.dart';

void main() {
  test('cells with commas, quotes and line breaks are quoted', () {
    final bytes = writeCsv([
      ['Date', 'Workout'],
      ['2026-12-27', 'Push, "heavy"\né', 8, null, 82.5],
    ]);
    expect(bytes.take(3), [0xEF, 0xBB, 0xBF]);
    expect(utf8.decode(bytes.sublist(3)), 'Date,Workout\r\n2026-12-27,"Push, ""heavy""\né",8,,82.5\r\n');
  });
}
