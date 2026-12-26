import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/theme/theme.dart';
import 'package:jim_bro/widgets/suggest_field.dart';

import '../helpers.dart';

void main() {
  setUpAll(loadFonts);
  late TextEditingController controller;

  Future<void> show(WidgetTester tester, List<String> options, {double height = 600, Alignment alignment = Alignment.topCenter}) async {
    controller = TextEditingController();
    addTearDown(controller.dispose);
    tester.view.physicalSize = Size(400, height);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: darkMode,
      home: Scaffold(body: Align(alignment: alignment, child: SuggestField(controller: controller, options: options))),
    ));
  }

  final input = find.byType(TextField);

  testWidgets('options that start with the text come first', (tester) async {
    await show(tester, ['Leg Curl', 'Curl', 'DB Curl', 'Squat']);
    await type(tester, input, 'cur');
    double top(String text) => tester.getTopLeft(find.text(text)).dy;
    expect(find.text('Squat'), findsNothing);
    expect(top('Curl'), lessThan(top('Leg Curl')));
    await type(tester, input, 'curl leg');
    expect(find.text('DB Curl'), findsNothing);
    await tap(tester, find.text('Leg Curl'));
    expect(controller.text, 'Leg Curl');
  });

  testWidgets('nothing is suggested once the text is complete', (tester) async {
    await show(tester, ['Curl', 'Curl machine']);
    await type(tester, input, 'curl');
    expect(find.text('Curl machine'), findsNothing);
  });

  testWidgets('a tap elsewhere closes the list, typing opens it again', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    await show(tester, ['Curl', 'Crunch']);
    await tap(tester, input);
    expect(find.text('Crunch'), findsOneWidget);
    await tester.tapAt(const Offset(200, 500));
    await tester.pumpAndSettle();
    expect(find.text('Crunch'), findsNothing);
    expect(tester.testTextInput.hasAnyClients, isTrue, reason: 'the phone keyboard stays open');
    tester.testTextInput.closeConnection();
    tester.widget<TextField>(input).focusNode!.unfocus();
    await tester.pumpAndSettle();
    tester.widget<TextField>(input).focusNode!.requestFocus();
    await tester.pumpAndSettle();
    expect(find.text('Crunch'), findsNothing, reason: 'coming back from another window');
    await type(tester, input, 'c');
    expect(find.text('Crunch'), findsOneWidget);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('the list opens above the field when there is no room below it', (tester) async {
    await show(tester, ['Curl', 'Crunch'], alignment: Alignment.bottomCenter);
    await tap(tester, input);
    expect(tester.getBottomLeft(find.text('Crunch')).dy, lessThanOrEqualTo(tester.getTopLeft(input).dy));
    expect(tester.getTopLeft(find.text('Curl')).dy, greaterThan(400), reason: 'right next to it');
  });
}
