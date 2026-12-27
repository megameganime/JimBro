import 'dart:ui' show Locale;

import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

/// Writes dates and numbers the way the device does. All texts stay in English.
abstract final class Formats {
  static const _american = 'en_US';

  static String _locale = _american;
  static bool _hasDates = false;

  /// Uses the language and region of the device.
  static void follow(Locale device) {
    if (!_hasDates) initializeDateFormatting();
    _hasDates = true;
    _locale = _find(device.languageCode, device.countryCode);
    // like all other numbers in the app
    DateFormat.useNativeDigitsByDefaultFor(_locale, false);
  }

  static String _find(String language, String? country) {
    final exact = '${language}_$country';
    if (DateFormat.localeExists(exact)) return exact;
    // English in a region without its own, such as Romania
    if (language == 'en') return country == null ? _american : 'en_GB';
    return DateFormat.localeExists(language) ? language : _american;
  }

  /// English for the calendars, with the order and the first day of the week of the device.
  static Locale get calendar {
    if (DateFormat.yMd(_locale).pattern!.startsWith('M')) return const Locale('en', 'US');
    const sunday = 6;
    return Locale('en', DateFormat.yMd(_locale).dateSymbols.FIRSTDAYOFWEEK == sunday ? 'IN' : 'GB');
  }

  static const calendars = [Locale('en', 'US'), Locale('en', 'GB'), Locale('en', 'IN')];

  /// Such as 12/27/2026 or 27.12.2026.
  static String date(DateTime day) => DateFormat.yMd(_locale).format(day);

  /// Such as 12/27 or 27.12.
  static String shortDate(DateTime day) => DateFormat.Md(_locale).format(day);

  /// Such as 12/2026 or 12.2026.
  static String month(DateTime day) => DateFormat.yM(_locale).format(day);

  /// Such as 72.5 or 72,5.
  static String decimal(double value, [int digits = 1]) {
    final text = value.toStringAsFixed(digits);
    return NumberFormat.decimalPattern(_locale).symbols.DECIMAL_SEP == ',' ? text.replaceAll('.', ',') : text;
  }
}
