import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'colors.dart';
import 'constants.dart';
import 'responsive.dart';

/// AppTheme — Brutalist Minimalism + Glassmorphism Theme
/// Sharp 4px–6px corners, 1.5px pitch-black ink borders, Inter + JetBrains Mono.
class AppTheme {
  static const double _radius = 6.0;

  static TextStyle _buttonTextStyle({Color? color}) => GoogleFonts.inter(
        fontSize: 13.5,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.6,
        color: color,
      );

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      splashFactory: InkRipple.splashFactory,
      scaffoldBackgroundColor: AppColors.scaffoldBackground,
      iconTheme: const IconThemeData(color: AppColors.trueBlack, size: 22),
      colorScheme: const ColorScheme.light(
        primary: AppColors.orange,
        onPrimary: AppColors.trueWhite,
        secondary: AppColors.trueBlack,
        onSecondary: AppColors.trueWhite,
        secondaryContainer: Color(0xFFFFE4D4),
        onSecondaryContainer: AppColors.trueBlack,
        error: AppColors.redAlert,
        surface: AppColors.trueWhite,
        onSurface: AppColors.trueBlack,
        onSurfaceVariant: AppColors.lightGray,
        outline: AppColors.trueBlack,
      ),
      textTheme: GoogleFonts.interTextTheme(
        const TextTheme(
          displayLarge: TextStyle(
            fontSize: AppConstants.fontSizeXXLarge,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.8,
            color: AppColors.trueBlack,
          ),
          headlineMedium: TextStyle(
            fontSize: AppConstants.fontSizeLarge,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
            color: AppColors.trueBlack,
          ),
          titleLarge: TextStyle(
            fontSize: AppConstants.fontSizeBody,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.2,
            color: AppColors.trueBlack,
          ),
          bodyLarge: TextStyle(
            fontSize: AppConstants.fontSizeBody,
            fontWeight: FontWeight.w500,
            color: AppColors.trueBlack,
          ),
          bodyMedium: TextStyle(
            fontSize: AppConstants.fontSizeMedium,
            fontWeight: FontWeight.w500,
            color: AppColors.lightGray,
          ),
          bodySmall: TextStyle(
            fontSize: AppConstants.fontSizeSmall,
            fontWeight: FontWeight.w500,
            color: AppColors.lightGray,
          ),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.scaffoldBackground,
        foregroundColor: AppColors.trueBlack,
        elevation: 0,
        scrolledUnderElevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: GoogleFonts.inter(
          fontSize: 16,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.4,
          color: AppColors.trueBlack,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.trueWhite,
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_radius),
          side: const BorderSide(color: AppColors.trueBlack, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.trueBlack,
          foregroundColor: AppColors.trueWhite,
          elevation: 0,
          minimumSize: const Size(64, AppConstants.minTouchTarget),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_radius),
            side: const BorderSide(color: AppColors.trueBlack, width: 1.5),
          ),
          textStyle: _buttonTextStyle(color: AppColors.trueWhite),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.trueBlack,
          backgroundColor: AppColors.trueWhite,
          side: const BorderSide(color: AppColors.trueBlack, width: 1.5),
          minimumSize: const Size(64, AppConstants.minTouchTarget),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_radius),
          ),
          textStyle: _buttonTextStyle(color: AppColors.trueBlack),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.trueWhite,
        selectedColor: AppColors.trueBlack,
        labelStyle: GoogleFonts.jetBrainsMono(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
        ),
        secondaryLabelStyle: GoogleFonts.jetBrainsMono(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: AppColors.trueWhite,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
          side: const BorderSide(color: AppColors.trueBlack, width: 1.25),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.trueWhite,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_radius),
          borderSide: const BorderSide(color: AppColors.trueBlack, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_radius),
          borderSide: const BorderSide(color: AppColors.trueBlack, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_radius),
          borderSide: const BorderSide(color: AppColors.orange, width: 2.0),
        ),
      ),
    );
  }

  static ThemeData themeFor(BuildContext context) {
    final base = lightTheme;
    final r = context.r;
    return base.copyWith(
      textTheme: base.textTheme.copyWith(
        displayLarge: base.textTheme.displayLarge?.copyWith(
          fontSize: r.rsp(R.fsXXLarge),
        ),
        headlineMedium: base.textTheme.headlineMedium?.copyWith(
          fontSize: r.rsp(R.fsLarge),
        ),
        titleLarge: base.textTheme.titleLarge?.copyWith(
          fontSize: r.rsp(R.fsBody),
        ),
        bodyLarge: base.textTheme.bodyLarge?.copyWith(
          fontSize: r.rsp(R.fsBody),
        ),
        bodyMedium: base.textTheme.bodyMedium?.copyWith(
          fontSize: r.rsp(R.fsMedium),
        ),
        bodySmall: base.textTheme.bodySmall?.copyWith(
          fontSize: r.rsp(R.fsSmall),
        ),
      ),
    );
  }
}
