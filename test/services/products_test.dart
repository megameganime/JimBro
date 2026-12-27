import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/models/product.dart';
import 'package:jim_bro/services/products.dart';

import '../helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(useEmptyApp);

  test('barcodes are read in all their forms', () {
    for (final (text, barcode) in [
      ('3017624010701', jarBarcode),
      (' 3 017624-010701 ', jarBarcode),
      ('03017624010701', jarBarcode),
      ('96385074', '96385074'), // short
      ('036000291452', '0036000291452'), // American
      ('04252614', '0042100005264'), // short American
      ('01234565', '0012345000065'),
      ('3017624010702', null), // a wrong digit
      ('301762401070', null),
      ('13017624010708', null), // a box with many of them
      ('301762401070x', null),
      ('', null),
    ]) {
      expect(Product.parseBarcode(text), barcode, reason: text);
    }
  });

  test('impossible values of a product are left out', () {
    Product? read(Map<String, Object?> json) => Product.tryParse('1', json);
    final odd = read({
      'product_name': '  Oat \n drink ',
      'serving_quantity': '250',
      'nutriments': {'energy-kcal_100g': 4600, 'energy_100g': 193, 'proteins_100g': -1},
    })!;
    expect([odd.name, odd.kcal!.round(), odd.protein, odd.serving], ['Oat drink', 46, null, 250]);
    final empty = read({'product_name': 'x' * 500, 'brands': null, 'serving_quantity': 0, 'nutriments': []})!;
    expect([empty.name.length, empty.kcal, empty.protein, empty.serving], [80, null, null, null]);
    expect(read({'product_name': 'Ham', 'brands': 'Example, Other'})!.name, 'Ham (Example)', reason: 'the app has its own ham');
    expect(read({'product_name': 'ham'})!.name, 'ham (scanned)');
    expect(read({'product_name': ' '}), isNull);
    expect(read({}), isNull);
  });

  test('only the barcode is sent, and the answer is kept', () async {
    final requests = answerAboutFood();
    final product = (await Products.instance.lookUp(jarBarcode))!;
    expect([product.name, product.kcal, product.protein, product.serving], ['Hazelnut spread', 539, 6.3, 15]);
    final request = requests.single;
    expect(request.url.path, '/api/v2/product/$jarBarcode');
    expect(request.url.queryParameters.keys, ['fields']);
    expect(request.headers.keys, ['User-Agent']);
    expect(request.headers['User-Agent'], startsWith('JimBro/'));
    expect((await StorageService.getProduct(jarBarcode))!.kcal, 539);
    expect(await Products.instance.lookUp('96385074'), isNull);
    expect(await StorageService.getProduct('96385074'), isNull);
  });

  test('says why there is no answer', () async {
    Matcher says(String text) => throwsA(isA<ProductException>().having((error) => error.message, 'message', contains(text)));
    for (final (status, text) in [(429, 'busy'), (503, 'busy'), (500, 'problem')]) {
      answerAboutFood(status: status);
      await expectLater(Products.instance.lookUp(jarBarcode), says(text), reason: '$status');
    }
    answerAboutFood(status: 404);
    expect(await Products.instance.lookUp(jarBarcode), isNull);
    await expectLater(Products(connect: () => MockClient((_) async => http.Response('<html>', 200))).lookUp(jarBarcode), says('problem'));
    await expectLater(Products(connect: () => MockClient((_) async => throw http.ClientException('broken'))).lookUp(jarBarcode), says('online'));

    final requests = answerAboutFood();
    for (var i = 0; i < 15; i++) {
      await Products.instance.lookUp(jarBarcode);
    }
    await expectLater(Products.instance.lookUp(jarBarcode), says('busy'));
    expect(requests, hasLength(15), reason: 'more are not allowed in a minute');
  });
}
