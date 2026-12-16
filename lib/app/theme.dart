import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Central palette. Tweak these to re-skin the whole portfolio.
abstract final class AppColors {
  static const background = Color(0xFF07080D);
  static const surface = Color(0xFF10121A);
  static const surfaceRaised = Color(0xFF161925);
  static const border = Color(0xFF232738);
  static const textPrimary = Color(0xFFF2F4FA);
  static const textSecondary = Color(0xFF9AA1B8);
  static const textMuted = Color(0xFF636A82);

  /// Primary kinetic accent (electric lime).
  static const accent = Color(0xFFC8F65A);

  /// Secondary accents used in gradients and glows.
  static const violet = Color(0xFF8B6CFF);
  static const cyan = Color(0xFF3DD9F5);
  static const coral = Color(0xFFFF7A6B);

  /// Status colours.
  static const live = Color(0xFF34D27B);
  static const unreleased = Color(0xFFFFB84D);

  static const heroGradient = LinearGradient(
    colors: [accent, cyan, violet],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

abstract final class AppTheme {
  static ThemeData get dark {
    final base = ThemeData(
      brightness: Brightness.dark,
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.accent,
        onPrimary: AppColors.background,
        secondary: AppColors.violet,
        surface: AppColors.surface,
        onSurface: AppColors.textPrimary,
        outline: AppColors.border,
      ),
    );

    final body = GoogleFonts.interTextTheme(base.textTheme);
    final display = GoogleFonts.spaceGroteskTextTheme(base.textTheme);

    return base.copyWith(
      textTheme: body.copyWith(
        displayLarge: display.displayLarge?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -2.5,
          height: 1.0,
          color: AppColors.textPrimary,
        ),
        displayMedium: display.displayMedium?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -1.6,
          height: 1.05,
          color: AppColors.textPrimary,
        ),
        displaySmall: display.displaySmall?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -1,
          color: AppColors.textPrimary,
        ),
        headlineMedium: display.headlineMedium?.copyWith(
          fontWeight: FontWeight.w600,
          letterSpacing: -0.5,
          color: AppColors.textPrimary,
        ),
        headlineSmall: display.headlineSmall?.copyWith(
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
        titleLarge: display.titleLarge?.copyWith(
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
        titleMedium: body.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
        bodyLarge: body.bodyLarge?.copyWith(
          color: AppColors.textSecondary,
          height: 1.6,
        ),
        bodyMedium: body.bodyMedium?.copyWith(
          color: AppColors.textSecondary,
          height: 1.55,
        ),
        labelLarge: body.labelLarge?.copyWith(
          fontWeight: FontWeight.w600,
          letterSpacing: 0.2,
        ),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: AppColors.surfaceRaised,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.border),
        ),
        textStyle: const TextStyle(color: AppColors.textPrimary, fontSize: 12),
      ),
      splashFactory: InkSparkle.splashFactory,
    );
  }
}
