import 'package:material_ui/material_ui.dart';

class AppColors {
  AppColors._();

  // Brand Primary & Accent
  static const Color primaryLight = Color(0xFF0F62FE);
  static const Color primaryDark = Color(0xFF4589FF);
  static const Color accentTeal = Color(0xFF00BFA5);

  // Market Bullish / Bearish Semantic Colors
  static const Color profitGreenLight = Color(0xFF00875A);
  static const Color profitGreenDark = Color(0xFF00C853);
  static const Color lossRedLight = Color(0xFFD93025);
  static const Color lossRedDark = Color(0xFFFF5252);

  // Tick Flash Overlay Tints (High contrast, zero eye-strain)
  static const Color tickFlashUpLight = Color(0x2E00875A);
  static const Color tickFlashUpDark = Color(0x3800C853);
  static const Color tickFlashDownLight = Color(0x2ED93025);
  static const Color tickFlashDownDark = Color(0x38FF5252);

  // Neutral Surfaces - Light
  static const Color backgroundLight = Color(0xFFF4F6F9);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceElevatedLight = Color(0xFFF9FAFC);
  static const Color borderLight = Color(0xFFE1E5EB);
  static const Color textPrimaryLight = Color(0xFF111827);
  static const Color textSecondaryLight = Color(0xFF5A6577);

  // Neutral Surfaces - Dark (OLED-friendly deep slate)
  static const Color backgroundDark = Color(0xFF0B0E14);
  static const Color surfaceDark = Color(0xFF131722);
  static const Color surfaceElevatedDark = Color(0xFF1C2230);
  static const Color borderDark = Color(0xFF283042);
  static const Color textPrimaryDark = Color(0xFFF3F4F6);
  static const Color textSecondaryDark = Color(0xFF9CA3AF);

  static Color profitColor(Brightness brightness) =>
      brightness == Brightness.dark ? profitGreenDark : profitGreenLight;

  static Color lossColor(Brightness brightness) =>
      brightness == Brightness.dark ? lossRedDark : lossRedLight;

  static Color flashUpColor(Brightness brightness) =>
      brightness == Brightness.dark ? tickFlashUpDark : tickFlashUpLight;

  static Color flashDownColor(Brightness brightness) =>
      brightness == Brightness.dark ? tickFlashDownDark : tickFlashDownLight;
}
