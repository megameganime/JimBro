import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/services/updates.dart';
import 'package:jim_bro/version.dart';
import 'package:jim_bro/widgets/glass.dart';

import '../helpers.dart';

void main() {
  setUpAll(loadFonts);
  setUp(useEmptyApp);

  Future<void> check(WidgetTester tester) async {
    await startApp(tester);
    await tap(tester, find.byTooltip('Settings'));
    await tester.scrollUntilVisible(find.text('Check for updates'), 300, scrollable: find.byType(Scrollable).last);
    await tap(tester, find.text('Check for updates'));
  }

  ButtonStyleButton button(WidgetTester tester, String text) =>
      tester.widget(find.ancestor(of: find.text(text), matching: find.bySubtype<ButtonStyleButton>()));

  testWidgets('says when the newest version is running', (tester) async {
    await check(tester);
    expect(find.text('Version $appVersion is the newest'), findsOneWidget);
    expect(find.byType(GlassDialog), findsNothing);
  });

  testWidgets('says why it couldn\'t check, and can check again', (tester) async {
    publish(null, status: 403);
    await check(tester);
    expect(find.textContaining('too often'), findsOneWidget);
    publish(null);
    await tap(tester, find.text('Check for updates'));
    expect(find.text('Version $appVersion is the newest'), findsOneWidget);
  });

  testWidgets('shows what is new and how the download goes', (tester) async {
    final update = publish('999.0.0', notes: 'Welcome\n\n<!-->\n\n### Fixes\n- Something new\n\n<!-->\n\nWhich file to download');
    await check(tester);
    expect(find.text('Version 999.0.0'), findsOneWidget);
    expect(find.text('Fixes'), findsOneWidget);
    expect(find.text('Something new'), findsOneWidget);
    expect(find.textContaining(RegExp('Welcome|download')), findsNothing);
    expect(find.byType(GradientBar), findsNothing);

    await tap(tester, find.text('Update (62 MB)'));
    update.progress.add(0.5);
    await tester.pumpAndSettle();
    expect(tester.widget<GradientBar>(find.byType(GradientBar)).value, 0.5);
    expect(button(tester, 'Update (62 MB)').enabled, isFalse);
    expect(button(tester, 'Cancel').enabled, isTrue);

    // too late to cancel
    update.progress.add(1);
    await tester.pumpAndSettle();
    expect(button(tester, 'Cancel').enabled, isFalse);

    // back from Android's installer without installing it
    await update.progress.close();
    await tester.pumpAndSettle();
    expect(button(tester, 'Update (62 MB)').enabled, isTrue);
  });

  testWidgets('can be cancelled', (tester) async {
    final update = publish('999.0.0');
    await check(tester);
    await tap(tester, find.text('Update (62 MB)'));
    expect(update.progress.hasListener, isTrue);
    await tap(tester, find.text('Cancel'));
    expect(find.byType(GlassDialog), findsNothing);
    expect(update.progress.hasListener, isFalse);
  });

  testWidgets('can be tried again, or opens the website where it can\'t work', (tester) async {
    final opened = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/url_launcher'), (call) async {
      opened.add((call.arguments as Map)['url']);
      return true;
    });
    final update = publish('999.0.0');
    await check(tester);
    await tap(tester, find.text('Update (62 MB)'));
    update.progress.addError(const UpdateException('The download is incomplete. Try again.'));
    await waitUntil(tester, () => isThere(find.text('The download is incomplete. Try again.')));
    expect(find.text('The download is incomplete. Try again.'), findsOneWidget);

    await tap(tester, find.text('Update (62 MB)'));
    expect(find.text('The download is incomplete. Try again.'), findsNothing);
    update.progress.addError(const UpdateException('Not allowed.', needsWebsite: true));
    await tap(tester, find.text('Open website'));
    expect(opened, ['https://example.com/v999.0.0']);
  });

  testWidgets('opens the website where the app can\'t install anything', (tester) async {
    publish('999.0.0').fileSuffix = null;
    await check(tester);
    expect(find.text('Open website'), findsOneWidget);
    expect(find.textContaining('MB'), findsNothing);
  });
}
