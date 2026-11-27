import 'package:flutter/material.dart';
import 'package:manitfirst/utils/storage.dart';
import 'package:manitfirst/utils/utility.dart';

class MyTheme extends ChangeNotifier {
  static const Color primary = Colors.orange;
  static const Color halkaPrimary = Color(0xFFFFE0B2);
  static const Color lightBg = Color(0xFFF6F7FB);
  static const Color lightCard = Colors.white;
  static const Color lightBorder = Color(0xFFE5EAF0);
  static const Color darkBg = Color(0xFF14161B);
  static const Color darkCard = Color(0xFF1E222A);
  static const Color darkBorder = Color(0xFF2E3440);

  ThemeMode mode = ThemeMode.light;

  ThemeMode get themeMode => mode;

  MyTheme() {
    loadTheme();
  }

  static final lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: lightBg,
    primaryColor: primary,
    cardColor: lightCard,
    dividerColor: lightBorder,
    fontFamily: 'regular',
    colorScheme: ColorScheme.fromSeed(
      seedColor: primary,
      primary: primary,
      secondary: Colors.deepOrange,
      surface: lightCard,
      brightness: Brightness.light,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: primary,
      foregroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 1,
      iconTheme: IconThemeData(color: Colors.white),
      titleTextStyle: TextStyle(
        color: Colors.white,
        fontSize: 19,
        fontWeight: FontWeight.w700,
        fontFamily: 'regular',
      ),
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
      titleTextStyle: TextStyle(
        fontWeight: FontWeight.bold,
        fontSize: 20,
        color: Colors.black,
        fontFamily: 'regular',
      ),
      contentTextStyle: TextStyle(color: Colors.black),
    ),
    drawerTheme: const DrawerThemeData(backgroundColor: lightCard),
    cardTheme: CardThemeData(
      margin: EdgeInsets.zero,
      color: lightCard,
      elevation: 0,
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: lightBorder, width: 1),
        borderRadius: BorderRadius.circular(12),
      ),
    ),
    textTheme: const TextTheme(
      headlineSmall: TextStyle(color: Color(0xFF0F172A)),
      bodyLarge: TextStyle(color: Color(0xFF1E293B)),
      bodyMedium: TextStyle(color: Color(0xFF334155)),
      bodySmall: TextStyle(
        fontFamily: 'regular',
        fontSize: 12,
        color: Color(0xFF64748B),
      ),
    ),
  );

  static final darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: darkBg,
    primaryColor: primary,
    cardColor: darkCard,
    dividerColor: darkBorder,
    fontFamily: 'regular',
    colorScheme: ColorScheme.fromSeed(
      seedColor: primary,
      primary: primary,
      secondary: Colors.orangeAccent,
      surface: darkCard,
      brightness: Brightness.dark,
    ),
    appBarTheme: const AppBarTheme(
      elevation: 0,
      scrolledUnderElevation: 1,
      backgroundColor: primary,
      foregroundColor: Colors.white,
      iconTheme: IconThemeData(color: Colors.white),
      titleTextStyle: TextStyle(
        color: Colors.white,
        fontSize: 19,
        fontWeight: FontWeight.w700,
        fontFamily: 'regular',
      ),
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: darkCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
      titleTextStyle: TextStyle(
        fontWeight: FontWeight.bold,
        fontSize: 20,
        color: Colors.white,
        fontFamily: 'regular',
      ),
      contentTextStyle: TextStyle(color: Colors.white),
    ),
    drawerTheme: const DrawerThemeData(backgroundColor: darkCard),
    cardTheme: CardThemeData(
      color: darkCard,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: darkBorder, width: 1),
      ),
    ),
    textTheme: const TextTheme(
      headlineSmall: TextStyle(color: Colors.white),
      bodyLarge: TextStyle(color: Color(0xFFF1F5F9)),
      bodyMedium: TextStyle(color: Color(0xFFE2E8F0)),
      bodySmall: TextStyle(
        fontFamily: 'regular',
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: Color(0xFF94A3B8),
      ),
    ),
  );

  Future<void> loadTheme() async {
    try {
      mode = Utils.isDarkTheme() ? ThemeMode.dark : ThemeMode.light;
      notifyListeners();
    } catch (_) {
      Utils.showToast(msg: 'Error loading theme');
    }
  }

  Future<void> setTheme() async {
    try {
      mode = mode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
      notifyListeners();
      await LocalStorage.setBoolean('theme', mode == ThemeMode.dark);
    } catch (_) {
      mode = mode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
      notifyListeners();
      Utils.showToast(msg: 'Failed to change theme');
    }
  }
}
