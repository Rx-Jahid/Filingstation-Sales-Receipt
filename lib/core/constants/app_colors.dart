import 'package:material_ui/material_ui.dart';

/// Midnight Plum, Berry Magenta & Coral-Rose Palette (matching sbbturfzone)
class AppColors {
  AppColors._();

  // Brand — Midnight Plum, Berry & Coral
  static const Color primary = Color(0xFF6C1D5F); // Royal Plum-Magenta
  static const Color primaryLight = Color(0xFFD9467A); // Vibrant Berry Rose
  static const Color primaryDark = Color(0xFF240B36); // Deep Midnight Plum
  static const Color primaryBlue = Color(0xFF8E246E); // Berry Plum
  static const Color primaryAccent = Color(0xFFF2707D); // Warm Coral Glow
  static const Color goldAccent = Color(0xFFF79489); // Soft Peach-Coral
  static const Color cream = Color(0xFFFDE8E8); // Soft Blush

  // Header Gradient — Deep Midnight Plum to Vibrant Berry-Rose
  static const LinearGradient headerGradient = LinearGradient(
    colors: [
      Color(0xFF240B36),
      Color(0xFF7B1F65),
      Color(0xFFD63B74),
    ],
    stops: [0.0, 0.55, 1.0],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Action / Highlight Gradient
  static const LinearGradient actionGradient = LinearGradient(
    colors: [
      Color(0xFF4A1259),
      Color(0xFFC2316B),
    ],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  // Soft Blush-Coral Surface Gradient
  static const LinearGradient softSurfaceGradient = LinearGradient(
    colors: [
      Color(0xFFFDF0F3),
      Color(0xFFFCE2E8),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Canvas & Surfaces
  static const Color background = Color(0xFFFCF6F8);
  static const Color surface = Colors.white;
  static const Color ink = Color(0xFF240B36);
  static const Color border = Color(0xFFEDD8E2);

  // Status / Danger
  static const Color danger = Color(0xFFD62828);
  static const Color dangerBg = Color(0xFFFDECEC);

  // Text
  static const Color textPrimary = Color(0xFF240B36);
  static const Color textSecondary = Color(0xFF5B4B63);
  static const Color textTertiary = Color(0xFF7D6C85);
  static const Color textOnPrimary = Colors.white;

  // Misc
  static const Color divider = Color(0xFFF6E8EE);
}
