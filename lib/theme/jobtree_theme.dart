import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

/// Jobtree brand tokens + Material 3 theme applied app-wide (except onboarding flow screens).
class JobtreeColors {
  JobtreeColors._();

  static const primary = Color(0xFF3D3D7B);
  static const primaryLight = Color(0xFF5C5C9A);
  static const accent = Color(0xFFF9A825);
  static const accentGreen = Color(0xFF4CAF50);
  static const surface = Color(0xFFF7F8FC);
  static const card = Colors.white;
  static const textPrimary = Color(0xFF121A2C);
  static const textSecondary = Color(0xFF6B7280);
  static const border = Color(0xFFE8ECF4);
  static const cardBorder = Color(0xFFFFE082);
  static const error = Color(0xFFD32F2F);
}

class JobtreeTheme {
  JobtreeTheme._();

  static ThemeData light() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: JobtreeColors.primary,
        primary: JobtreeColors.primary,
        secondary: JobtreeColors.accent,
        surface: JobtreeColors.surface,
        error: JobtreeColors.error,
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: JobtreeColors.surface,
      splashFactory: InkRipple.splashFactory,
    );

    final textTheme = GoogleFonts.plusJakartaSansTextTheme(base.textTheme).apply(
      bodyColor: JobtreeColors.textPrimary,
      displayColor: JobtreeColors.textPrimary,
    );

    return base.copyWith(
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: true,
        backgroundColor: JobtreeColors.card,
        foregroundColor: JobtreeColors.textPrimary,
        surfaceTintColor: Colors.transparent,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w600,
          fontSize: 17,
          color: JobtreeColors.textPrimary,
        ),
        iconTheme: const IconThemeData(color: JobtreeColors.textPrimary),
      ),
      cardTheme: CardThemeData(
        color: JobtreeColors.card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: JobtreeColors.border, width: 1),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: JobtreeColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          minimumSize: const Size(0, 48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: JobtreeColors.primary,
          side: const BorderSide(color: JobtreeColors.primary, width: 1.2),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          minimumSize: const Size(0, 44),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: JobtreeColors.primary,
          textStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: JobtreeColors.card,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: JobtreeColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: JobtreeColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: JobtreeColors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: JobtreeColors.error),
        ),
        labelStyle: textTheme.bodyMedium?.copyWith(color: JobtreeColors.textSecondary),
        hintStyle: textTheme.bodyMedium?.copyWith(color: JobtreeColors.textSecondary.withValues(alpha: 0.7)),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: JobtreeColors.primary,
        foregroundColor: Colors.white,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(16))),
      ),
      dividerTheme: const DividerThemeData(color: JobtreeColors.border, thickness: 1, space: 1),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        backgroundColor: JobtreeColors.textPrimary,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: JobtreeColors.primary,
      ),
      chipTheme: base.chipTheme.copyWith(
        side: const BorderSide(color: JobtreeColors.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }
}
