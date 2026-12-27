import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/models/product.dart';
import 'package:jim_bro/version.dart';

/// Tells the user why a product can't be looked up right now.
class ProductException implements Exception {
  final String message;

  const ProductException(this.message);

  @override
  String toString() => message;
}

/// Finds packaged food by its barcode. What was found once is kept on the device.
class Products {
  static Products instance = Products();

  static const _perMinute = 15; // what Open Food Facts allows

  final http.Client Function() _connect;
  final _lookups = <DateTime>[];

  Products({http.Client Function() connect = http.Client.new}) : _connect = connect;

  /// Asks Open Food Facts, a free database made by volunteers. Sends nothing but the [barcode].
  /// Returns null for an unknown product and throws a [ProductException] without an answer.
  Future<Product?> lookUp(String barcode) async {
    final now = DateTime.now();
    _lookups.removeWhere((time) => now.difference(time).abs() >= const Duration(minutes: 1));
    if (_lookups.length >= _perMinute) throw _busy;
    _lookups.add(now);

    final url = Uri.https('world.openfoodfacts.org', '/api/v2/product/$barcode', {
      'fields': 'product_name,product_name_en,brands,serving_quantity,nutriments',
    });
    final client = _connect();
    final http.Response response;
    try {
      response = await client
          // browsers send their own name
          .get(url, headers: {if (!kIsWeb) 'User-Agent': 'JimBro/$appVersion'})
          .timeout(const Duration(seconds: 20));
    } on Exception catch (error) {
      debugPrint('No answer from $url: $error');
      throw const ProductException('No connection. Are you online?');
    } finally {
      client.close();
    }
    if (response.statusCode == 404) return null;
    if (response.statusCode == 429 || response.statusCode == 503) throw _busy;
    if (response.statusCode != 200) throw _unreadable;
    final Object? json;
    try {
      json = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw _unreadable;
    }
    final product = json is Map ? Product.tryParse(barcode, json['product']) : null;
    if (product != null) await StorageService.saveProduct(product);
    return product;
  }

  static const _busy = ProductException('Open Food Facts is busy. Try again in a minute.');
  static const _unreadable = ProductException('Open Food Facts has a problem. Try again later.');
}
