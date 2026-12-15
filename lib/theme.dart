import 'package:flutter/material.dart';

/// Palet warna Rencove (sama dengan desain HiFi Sesi 8).
class C {
  static const pink = Color(0xFFB03A5B);
  static const plum = Color(0xFF4A1F2E);
  static const ink = Color(0xFF1E2430);
  static const muted = Color(0xFF5A616D);
  static const blush = Color(0xFFF6D9E1);
  static const tint = Color(0xFFFBEFF2);
  static const bg = Color(0xFFFBF8F9);
  static const line = Color(0xFFE9DDE1);
  static const border = Color(0xFFECE4E7);
  static const success = Color(0xFF5E9C86);
  static const successDark = Color(0xFF2F6B55);
  static const successTint = Color(0xFFE6F2EC);
  static const warnText = Color(0xFF7A4E0B);
  static const warnBar = Color(0xFFC98A2B);
  static const warnTint = Color(0xFFFFF3DC);
}

OutlineInputBorder _border(Color color) => OutlineInputBorder(
  borderRadius: BorderRadius.circular(12),
  borderSide: BorderSide(color: color),
);

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: C.pink)
      .copyWith(primary: C.pink, onPrimary: Colors.white);
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: C.bg,
    appBarTheme: const AppBarTheme(
      backgroundColor: C.bg,
      foregroundColor: C.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: C.ink,
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: _border(C.line),
      enabledBorder: _border(C.line),
      focusedBorder: _border(C.pink),
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: C.blush,
    ),
  );
}
