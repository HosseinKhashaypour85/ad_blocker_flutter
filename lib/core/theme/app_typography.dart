import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// PayamBan Typography Specification using Vazirmatn
/// Calibrated for optimal Persian RTL legibility and tabular numerals.
class AppTypography {
  AppTypography._();

  static const String fontFamily = 'Vazirmatn';

  // Base text style using GoogleFonts.vazirmatn with fallback
  static TextStyle _baseStyle({
    required double fontSize,
    required FontWeight fontWeight,
    required double lineHeightPx,
    Color color = AppColors.onSurface,
    bool isTabular = false,
  }) {
    return GoogleFonts.vazirmatn(
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: lineHeightPx / fontSize,
      color: color,
      fontFeatures: [
        if (isTabular) const FontFeature.tabularFigures(),
        const FontFeature.enable('ss01'), // Stylistic set for refined Persian figures
      ],
    );
  }

  // Display Typography
  static TextStyle displayLg({Color color = AppColors.onSurface}) => _baseStyle(
        fontSize: 36,
        fontWeight: FontWeight.w800,
        lineHeightPx: 48,
        color: color,
        isTabular: true,
      );

  static TextStyle displayLgMobile({Color color = AppColors.onSurface}) => _baseStyle(
        fontSize: 28,
        fontWeight: FontWeight.w800,
        lineHeightPx: 38,
        color: color,
        isTabular: true,
      );

  // Headlines
  static TextStyle headlineLg({Color color = AppColors.onSurface}) => _baseStyle(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        lineHeightPx: 40,
        color: color,
      );

  static TextStyle headlineLgMobile({Color color = AppColors.onSurface}) => _baseStyle(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        lineHeightPx: 32,
        color: color,
      );

  static TextStyle headlineMd({Color color = AppColors.onSurface}) => _baseStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        lineHeightPx: 30,
        color: color,
      );

  static TextStyle headlineSm({Color color = AppColors.onSurface}) => _baseStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        lineHeightPx: 28,
        color: color,
      );

  // Body
  static TextStyle bodyLg({Color color = AppColors.onSurface}) => _baseStyle(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        lineHeightPx: 28,
        color: color,
      );

  static TextStyle bodyMd({Color color = AppColors.onSurface}) => _baseStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        lineHeightPx: 24,
        color: color,
      );

  static TextStyle bodySm({Color color = AppColors.onSurfaceVariant}) => _baseStyle(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        lineHeightPx: 22,
        color: color,
      );

  // Labels & Badges
  static TextStyle labelLg({Color color = AppColors.onSurface}) => _baseStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        lineHeightPx: 20,
        color: color,
      );

  static TextStyle labelMd({Color color = AppColors.onSurface}) => _baseStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        lineHeightPx: 18,
        color: color,
      );

  static TextStyle labelSm({Color color = AppColors.onSurfaceVariant}) => _baseStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        lineHeightPx: 16,
        color: color,
      );

  /// Builds the Material TextTheme based on Vazirmatn
  static TextTheme buildTextTheme([Brightness brightness = Brightness.light]) {
    final defaultColor = brightness == Brightness.light ? AppColors.onSurface : AppColors.darkOnSurface;
    final variantColor = brightness == Brightness.light ? AppColors.onSurfaceVariant : AppColors.darkOnSurfaceVariant;

    return TextTheme(
      displayLarge: displayLg(color: defaultColor),
      displayMedium: displayLgMobile(color: defaultColor),
      headlineLarge: headlineLg(color: defaultColor),
      headlineMedium: headlineMd(color: defaultColor),
      headlineSmall: headlineSm(color: defaultColor),
      bodyLarge: bodyLg(color: defaultColor),
      bodyMedium: bodyMd(color: defaultColor),
      bodySmall: bodySm(color: variantColor),
      labelLarge: labelLg(color: defaultColor),
      labelMedium: labelMd(color: defaultColor),
      labelSmall: labelSm(color: variantColor),
    );
  }
}
