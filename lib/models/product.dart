import 'package:jim_bro/data/foods.dart';

/// Packaged food with a barcode.
class Product {
  final String barcode;
  final String name;

  /// Per 100 g or 100 ml, or null when they are unknown.
  final double? kcal, protein;

  /// The grams of a serving.
  final double? serving;

  /// Whether this comes from the food database instead of the user.
  final bool isLookedUp;

  const Product({required this.barcode, required this.name, this.kcal, this.protein, this.serving, this.isLookedUp = false});

  /// Reads what Open Food Facts says about [barcode]. Returns null without a name. Volunteers type
  /// the values in, so impossible ones are left out.
  static Product? tryParse(String barcode, Object? json) {
    if (json is! Map) return null;
    final name = _text(json['product_name']) ?? _text(json['product_name_en']);
    if (name == null) return null;
    final brand = _text('${json['brands'] ?? ''}'.split(',').first);
    final values = json['nutriments'] is Map ? json['nutriments'] as Map : const {};
    final kj = _number(values['energy_100g'], 4000);
    return Product(
      barcode: barcode,
      // the values of a food in the app are for the usual one
      name: Foods.find(name) == null ? name : '$name (${brand ?? 'scanned'})',
      kcal: _number(values['energy-kcal_100g'], 950) ?? _number(kj == null ? null : kj / 4.184, 950),
      protein: _number(values['proteins_100g'], 100),
      serving: switch (_number(json['serving_quantity'], 2000)) { final serving? when serving >= 1 => serving, _ => null },
      isLookedUp: true,
    );
  }

  static String? _text(Object? value) {
    if (value is! String) return null;
    final text = String.fromCharCodes(value.replaceAll(RegExp(r'[\x00-\x1f\s]+'), ' ').trim().runes.take(80)).trim();
    return text.isEmpty ? null : text;
  }

  static double? _number(Object? value, double max) {
    final number = value is num ? value.toDouble() : double.tryParse('$value');
    return number == null || number.isNaN || number < 0 || number > max ? null : number;
  }

  /// The digits of a barcode on packaged food, always in the same form, or null when a digit is
  /// wrong or missing.
  static String? parseBarcode(String text) {
    final digits = text.replaceAll(RegExp(r'[\s-]'), '');
    if (!RegExp(r'^\d+$').hasMatch(digits)) return null;
    return switch (digits.length) {
      // both kinds of short barcodes have 8 digits, and only the American ones start with 0
      8 when digits.startsWith('0') => _parseShort(digits) ?? (_isValid(digits) ? digits : null),
      8 => _isValid(digits) ? digits : _parseShort(digits),
      12 when _isValid(digits) => '0$digits',
      13 when _isValid(digits) => digits,
      14 when digits.startsWith('0') && _isValid(digits) => digits.substring(1),
      _ => null,
    };
  }

  static String? _parseShort(String digits) => switch (_expand(digits)) {
        final long? when _isValid(long) => '0$long',
        _ => null,
      };

  /// The last digit is calculated from the others.
  static bool _isValid(String digits) {
    var sum = 0;
    for (var i = 0; i < digits.length; i++) {
      sum += int.parse(digits[digits.length - 1 - i]) * (i.isOdd ? 3 : 1);
    }
    return sum % 10 == 0;
  }

  /// The 12 digits of the short barcodes on small packages in America, which leave out zeros.
  static String? _expand(String short) {
    if (short[0] != '0' && short[0] != '1') return null;
    final [a, b, c, d, e, last] = short.substring(1, 7).split('');
    final middle = switch (last) {
      '0' || '1' || '2' => '$a$b${last}0000$c$d$e',
      '3' => '$a$b${c}00000$d$e',
      '4' => '$a$b$c${d}00000$e',
      _ => '$a$b$c$d${e}0000$last',
    };
    return '${short[0]}$middle${short[7]}';
  }
}
