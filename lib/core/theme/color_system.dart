import 'package:flutter/material.dart';

/// Color system for the POS application
/// Provides consistent colors across light and dark themes
class AppColors {
  AppColors._();

  // Primary Colors
  static const Color primary = Color(0xFF2563EB);
  static const Color primaryLight = Color(0xFF3B82F6);
  static const Color primaryDark = Color(0xFF1D4ED8);

  // Secondary Colors
  static const Color secondary = Color(0xFF7C3AED);
  static const Color secondaryLight = Color(0xFF8B5CF6);
  static const Color secondaryDark = Color(0xFF6D28D9);

  // Accent Colors
  static const Color accent = Color(0xFF06B6D4);
  static const Color accentLight = Color(0xFF22D3EE);
  static const Color accentDark = Color(0xFF0891B2);

  // Success Colors
  static const Color success = Color(0xFF10B981);
  static const Color successLight = Color(0xFF34D399);
  static const Color successDark = Color(0xFF059669);

  // Warning Colors
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningLight = Color(0xFFFBBF24);
  static const Color warningDark = Color(0xFFD97706);

  // Error Colors
  static const Color error = Color(0xFFEF4444);
  static const Color errorLight = Color(0xFFF87171);
  static const Color errorDark = Color(0xFFDC2626);

  // Neutral Colors - Light Theme
  static const Color backgroundLight = Color(0xFFF8FAFC);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color dividerLight = Color(0xFFE2E8F0);
  static const Color textPrimaryLight = Color(0xFF0F172A);
  static const Color textSecondaryLight = Color(0xFF475569);
  static const Color textTertiaryLight = Color(0xFF94A3B8);
  static const Color textDisabledLight = Color(0xFFCBD5E1);

  // Neutral Colors - Dark Theme
  static const Color backgroundDark = Color(0xFF0F172A);
  static const Color surfaceDark = Color(0xFF1E293B);
  static const Color cardDark = Color(0xFF334155);
  static const Color dividerDark = Color(0xFF475569);
  static const Color textPrimaryDark = Color(0xFFF8FAFC);
  static const Color textSecondaryDark = Color(0xFFCBD5E1);
  static const Color textTertiaryDark = Color(0xFF94A3B8);
  static const Color textDisabledDark = Color(0xFF64748B);

  // Gradient
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, primaryLight],
  );

  static const LinearGradient secondaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [secondary, secondaryLight],
  );

  // Shadow Colors
  static Color shadowLight = Colors.black.withOpacity(0.08);
  static Color shadowDark = Colors.black.withOpacity(0.3);
}

/// Light color scheme
ColorScheme lightColorScheme = const ColorScheme(
  brightness: Brightness.light,
  primary: AppColors.primary,
  onPrimary: Colors.white,
  primaryContainer: AppColors.primaryLight,
  onPrimaryContainer: AppColors.primaryDark,
  secondary: AppColors.secondary,
  onSecondary: Colors.white,
  secondaryContainer: AppColors.secondaryLight,
  onSecondaryContainer: AppColors.secondaryDark,
  tertiary: AppColors.accent,
  onTertiary: Colors.white,
  tertiaryContainer: AppColors.accentLight,
  onTertiaryContainer: AppColors.accentDark,
  error: AppColors.error,
  onError: Colors.white,
  errorContainer: AppColors.errorLight,
  onErrorContainer: AppColors.errorDark,
  surface: AppColors.surfaceLight,
  onSurface: AppColors.textPrimaryLight,
  surfaceContainerHighest: AppColors.cardLight,
  onSurfaceVariant: AppColors.textSecondaryLight,
  outline: AppColors.dividerLight,
  outlineVariant: AppColors.textTertiaryLight,
  shadow: Colors.black,
  scrim: Colors.black54,
  inverseSurface: AppColors.surfaceDark,
  onInverseSurface: AppColors.textPrimaryDark,
  inversePrimary: AppColors.primaryLight,
);

/// Dark color scheme
ColorScheme darkColorScheme = const ColorScheme(
  brightness: Brightness.dark,
  primary: AppColors.primaryLight,
  onPrimary: Colors.white,
  primaryContainer: AppColors.primary,
  onPrimaryContainer: AppColors.primaryLight,
  secondary: AppColors.secondaryLight,
  onSecondary: Colors.white,
  secondaryContainer: AppColors.secondary,
  onSecondaryContainer: AppColors.secondaryLight,
  tertiary: AppColors.accentLight,
  onTertiary: Colors.white,
  tertiaryContainer: AppColors.accent,
  onTertiaryContainer: AppColors.accentLight,
  error: AppColors.errorLight,
  onError: Colors.white,
  errorContainer: AppColors.error,
  onErrorContainer: AppColors.errorLight,
  surface: AppColors.surfaceDark,
  onSurface: AppColors.textPrimaryDark,
  surfaceContainerHighest: AppColors.cardDark,
  onSurfaceVariant: AppColors.textSecondaryDark,
  outline: AppColors.dividerDark,
  outlineVariant: AppColors.textTertiaryDark,
  shadow: Colors.black,
  scrim: Colors.black87,
  inverseSurface: AppColors.surfaceLight,
  onInverseSurface: AppColors.textPrimaryLight,
  inversePrimary: AppColors.primary,
);
