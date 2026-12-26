import 'package:flutter/material.dart';
import 'package:jim_bro/theme/theme.dart';
import 'package:jim_bro/local_storage/storage_service.dart';

class ThemeProvider with ChangeNotifier {
  ThemeData _themeData = darkMode;

  ThemeProvider() {
    _getStoredTheme();
  }

  Future<void> _getStoredTheme() async {
    _themeData = await StorageService.getDarkMode() ? darkMode : lightMode;
    notifyListeners();
  }

  ThemeData get changeThemeDataTo => _themeData;

  set changeThemeDataTo(ThemeData chosenTheme) {
    _themeData = chosenTheme;
    notifyListeners();
  }

  bool isDarkMode() {
    return _themeData == darkMode;
  }

  Future<void> setDarkMode(bool makeDark) async {
    await StorageService.setDarkMode(makeDark);
  }

  void toggleTheme(bool makeDark) {
    if (makeDark) {
      changeThemeDataTo = darkMode;
      _themeData = darkMode;
      setDarkMode(true);
    } else {
      changeThemeDataTo = lightMode;
      _themeData = lightMode;
      setDarkMode(false);
    }
  } 
}
