import 'package:flutter/material.dart';

/// AppColors — Brutalist Minimalism + Glassmorphism Palette
/// Raw concrete white (#F7F6F2), Pitch Ink (#111111), Safety Orange (#FF5A00),
/// and high-contrast Red / Yellow / Green emergency signal colors.
class AppColors {
  AppColors._();

  // Core Brutalist Palette
  static const Color orange = Color(0xFFFF5A00);
  static const Color orangeDark = Color(0xFFD94800);
  static const Color orangeLight = Color(0xFFFF8533);

  static const Color trueBlack = Color(0xFF111111);
  static const Color trueWhite = Color(0xFFFFFFFF);
  static const Color concrete = Color(0xFFF4F3EF);
  static const Color concreteDark = Color(0xFFE8E6E0);

  // Semantic Aliases
  static const Color primary = orange;
  static const Color primaryDark = orangeDark;
  static const Color primaryLight = orangeLight;
  static const Color accent = orange;

  // Neutrals & Surfaces
  static const Color scaffoldBackground = concrete;
  static const Color scaffoldSurface = trueWhite;
  static const Color surface = Color(0xFFECEAE4);
  static const Color surfaceMuted = Color(0xFFE2DFD7);
  static const Color gray = Color(0xFFD0CEC6);
  static const Color grayLight = Color(0xFF8A8880);
  static const Color lightGray = Color(0xFF5A5852);

  static const Color border = trueBlack;
  static const Color borderSubtle = Color(0x33111111);
  static const Color borderLight = Color(0xFFD2D0C8);
  static const Color cardShadow = trueBlack;

  // Glassmorphism Tokens (Real Frosted Translucent Layers)
  static const Color glassFill = Color(0xB3FFFFFF); // 70% white
  static const Color glassFillDark = Color(0xCCFFFFFF); // 80% white
  static const Color glassTintBlack = Color(0xD9111111); // 85% obsidian
  static const Color glassBorder = Color(0x33111111);
  static const Color glassHighlight = Color(0x4DFFFFFF);

  // 3-Tier Emergency Status Tokens (Red / Yellow / Green)
  static const Color redAlert = Color(0xFFE11D48);
  static const Color redAlertDark = Color(0xFFBE123C);
  static const Color redAlertLight = Color(0xFFFF3358);
  static const Color redAlertBg = Color(0xFFFFE4E6);

  static const Color yellowAlert = Color(0xFFF59E0B);
  static const Color yellowAlertDark = Color(0xFFB45309);
  static const Color yellowAlertBg = Color(0xFFFEF3C7);

  static const Color greenSafe = Color(0xFF16A34A);
  static const Color greenSafeDark = Color(0xFF15803D);
  static const Color greenSafeBg = Color(0xFFDCFCE7);

  static const Color error = redAlert;
  static const Color warning = yellowAlert;
  static const Color success = greenSafe;

  // Gradients
  static const LinearGradient orangeGradient = LinearGradient(
    colors: [orangeLight, orange, orangeDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient redGradient = LinearGradient(
    colors: [redAlertLight, redAlert, redAlertDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient yellowGradient = LinearGradient(
    colors: [Color(0xFFFBBF24), yellowAlert, yellowAlertDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient greenGradient = LinearGradient(
    colors: [Color(0xFF22C55E), greenSafe, greenSafeDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
