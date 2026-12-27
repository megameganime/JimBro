import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/widgets/glass.dart';

import '../helpers.dart';

void main() {
  setUpAll(loadFonts);
  setUp(useEmptyApp);

  for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
    testWidgets('pages bounce at their ends on ${platform.name}, so the glass stays frosted', (tester) async {
      debugDefaultTargetPlatformOverride = platform;
      await startApp(tester);
      final card = find.byType(GlassCard).first, before = tester.getTopLeft(card).dy;
      final finger = await tester.startGesture(tester.getCenter(find.byType(Scrollable).first));
      for (var i = 0; i < 10; i++) {
        await finger.moveBy(const Offset(0, 20));
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(tester.getTopLeft(card).dy, greaterThan(before + 20));
      expect(find.byType(StretchingOverscrollIndicator), findsNothing);
      await finger.up();
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(card).dy, closeTo(before, 0.5));
      debugDefaultTargetPlatformOverride = null;
    });
  }
}
