import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/services/barcode_scanner.dart';

import '../helpers.dart';

void main() {
  setUp(useEmptyApp);

  FakeScanner scanner() => BarcodeScanner.instance as FakeScanner;
  String textOf(WidgetTester tester, String label) => tester.widget<TextField>(field(label)).controller!.text;

  Future<void> openForm(WidgetTester tester) async => tap(tester, find.byTooltip('Log food'));

  Future<void> scan(WidgetTester tester, String barcode) async {
    await tap(tester, find.byTooltip('Scan a barcode'));
    scanner().scan!(barcode);
    await tester.pumpAndSettle();
  }

  testWidgets('a product is looked up once, after asking', (tester) async {
    final requests = answerAboutFood();
    await startApp(tester);
    await openForm(tester);
    await scan(tester, '3017624010702'); // misread
    expect(find.text('Barcode'), findsOneWidget, reason: 'the camera tries again');
    scanner().scan!(jarBarcode);
    await tester.pumpAndSettle();
    expect(find.textContaining('Only the barcode is sent'), findsOneWidget);
    expect(requests, isEmpty, reason: 'the user has to agree');
    await tap(tester, find.text('Look up'));

    expect(find.text('From Open Food Facts'), findsOneWidget);
    expect([textOf(tester, 'Food (optional)'), textOf(tester, 'Amount in g (optional)'), textOf(tester, 'Calories (kcal)')],
        ['Hazelnut spread', '15', '81']);
    await type(tester, field('Amount in g (optional)'), '30');
    expect([textOf(tester, 'Calories (kcal)'), textOf(tester, 'Protein in g (optional)')], ['162', '1.9']);
    await tap(tester, find.text('Save'));
    final food = (await StorageService.getFoods()).single;
    expect([food.name, food.grams, food.kcal], ['Hazelnut spread', 30, 162]);

    // without internet
    answerAboutFood(status: 500);
    await openForm(tester);
    await scan(tester, jarBarcode);
    expect(textOf(tester, 'Amount in g (optional)'), '30', reason: 'like the last time');
    expect(textOf(tester, 'Calories (kcal)'), '162');
    expect((await StorageService.getProduct(jarBarcode))!.kcal, 539, reason: 'not rounded');

    // the user knows better
    await type(tester, field('Food (optional)'), 'Nut spread');
    await type(tester, field('Calories (kcal)'), '150');
    await tap(tester, find.text('Save'));
    final product = (await StorageService.getProduct(jarBarcode))!;
    expect([product.name, product.kcal, product.protein], ['Nut spread', 500, 6.3]);
    expect((await StorageService.getFoods()).last.name, 'Nut spread');
    expect(requests, hasLength(1));
  });

  testWidgets('another food after a scan has nothing to do with the barcode', (tester) async {
    await StorageService.allowProductLookups();
    await startApp(tester);
    await openForm(tester);
    await scan(tester, jarBarcode);
    await type(tester, field('Food (optional)'), 'egg');
    expect(find.text('From Open Food Facts'), findsNothing);
    await tap(tester, find.text('Save'));
    expect((await StorageService.getFoods()).single.name, 'egg');
    expect((await StorageService.getProduct(jarBarcode))!.name, 'Hazelnut spread');
  });

  testWidgets('an unknown product is added by hand once', (tester) async {
    scanner().isAvailable = false;
    await startApp(tester);
    await openForm(tester);
    Future<void> enter(String number) async {
      await tap(tester, find.byTooltip('Scan a barcode'));
      await type(tester, field('Number below the barcode'), number);
      await tap(tester, find.text('Search'));
    }

    await enter('123');
    expect(find.text('Check the number'), findsOneWidget);
    await tap(tester, find.text('Cancel').last);
    await enter('96385074');
    await tap(tester, find.text('Look up'));
    expect(find.text('Unknown product'), findsOneWidget);
    await tap(tester, find.text('Add by hand'));
    await type(tester, field('Food (optional)'), 'Oat bar');
    await type(tester, field('Amount in g (optional)'), '40');
    await type(tester, field('Calories (kcal)'), '170');
    await tap(tester, find.text('Save'));

    answerAboutFood(status: 500);
    await openForm(tester);
    await enter('96385074');
    expect([textOf(tester, 'Food (optional)'), textOf(tester, 'Amount in g (optional)'), textOf(tester, 'Calories (kcal)')],
        ['Oat bar', '40', '170']);
    expect(find.text('From Open Food Facts'), findsNothing);
  });

  testWidgets('says what went wrong, and offers to go on by hand', (tester) async {
    await StorageService.allowProductLookups();
    answerAboutFood(status: 500);
    scanner().isForbidden = true;
    await startApp(tester);
    await openForm(tester);
    await tap(tester, find.byTooltip('Scan a barcode'));
    expect(find.textContaining('may not use the camera'), findsOneWidget);
    await type(tester, field('Number below the barcode'), jarBarcode);
    await tap(tester, find.text('Search'));
    expect(find.textContaining('has a problem'), findsOneWidget);
    expect(find.text('By hand'), findsOneWidget);
    answerAboutFood();
    await tap(tester, find.text('Try again'));
    expect(textOf(tester, 'Food (optional)'), 'Hazelnut spread');
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });
}
