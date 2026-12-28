import 'package:flutter/material.dart';
import 'package:jim_bro/theme/theme.dart';
import 'package:jim_bro/local_storage/storage_service.dart';

class ThemeProvider with ChangeNotifier {
  bool _isDark = true;
  bool? _solidCards;

  ThemeProvider() {
    load();
  }

  Future<void> load() async {
    try {
      _isDark = await StorageService.getDarkMode();
      _solidCards = await StorageService.getSolidCards();
    } catch (error) {
      debugPrint('Look not loaded: $error'); // the first page says that nothing can be read
    }
    notifyListeners();
  }

  ThemeData get theme => appTheme(dark: _isDark, solid: _solidCards ?? false);

  /// For devices that ask for a high contrast.
  ThemeData get highContrastTheme => appTheme(dark: _isDark, solid: _solidCards ?? true);

  bool get isDarkMode => _isDark;

  void toggleTheme(bool makeDark) {
    _isDark = makeDark;
    notifyListeners();
    StorageService.setDarkMode(makeDark);
  }

  void setSolidCards(bool solidCards) {
    _solidCards = solidCards;
    notifyListeners();
    StorageService.setSolidCards(solidCards);
  }
}
