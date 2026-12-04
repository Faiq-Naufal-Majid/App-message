import 'package:flutter/material.dart';

/// Palet warna dan tema aplikasi SiBot.
/// Terinspirasi langsung dari referensi desain: hijau olive segar, abu gelap elegan,
/// dan latar kanvas terang yang bersih.
class AppTheme {
  static const Color primaryGreen = Color(0xFF78B13F);
  static const Color primaryGreenDark = Color(0xFF5D922B);
  static const Color primaryGreenSoft = Color(0xFFEAF4DF);

  static const Color darkSlate = Color(0xFF474E56);
  static const Color darkSlateLight = Color(0xFF5B636D);

  static const Color canvasBg = Color(0xFFF5F7F2);
  static const Color surfaceWhite = Color(0xFFFFFFFF);
  static const Color errorRed = Color(0xFFD64545);
  static const Color errorBg = Color(0xFFFDECEC);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryGreen,
        primary: primaryGreen,
        surface: canvasBg,
      ),
      scaffoldBackgroundColor: canvasBg,
      fontFamily: 'Roboto',
    );
  }
}
