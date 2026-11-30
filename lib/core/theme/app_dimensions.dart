import 'package:flutter/material.dart';

/// PayamBan Spacing, Radii, and Elevation Tokens
class AppDimensions {
  AppDimensions._();

  // Spacing (rem to logical pixels, 1rem = 16px)
  static const double spaceXs = 4.0; // 0.25rem
  static const double spaceSm = 8.0; // 0.5rem
  static const double spaceMd = 16.0; // 1.0rem
  static const double spaceLg = 24.0; // 1.5rem
  static const double spaceXl = 40.0; // 2.5rem

  static const double gutterMobile = 12.0; // 0.75rem
  static const double gutter = 24.0; // 1.5rem
  static const double marginMobile = 16.0; // 1.0rem
  static const double marginDesktop = 32.0; // 2.0rem

  // Corner Radii
  static const double radiusSm = 4.0; // 0.25rem
  static const double radiusDefault = 8.0; // 0.5rem
  static const double radiusMd = 12.0; // 0.75rem
  static const double radiusLg = 16.0; // 1.0rem
  static const double radiusXl = 24.0; // 1.5rem
  static const double radiusFull = 9999.0;

  // BorderRadius helpers
  static final BorderRadius roundedSm = BorderRadius.circular(radiusSm);
  static final BorderRadius roundedDefault = BorderRadius.circular(radiusDefault);
  static final BorderRadius roundedMd = BorderRadius.circular(radiusMd);
  static final BorderRadius roundedLg = BorderRadius.circular(radiusLg);
  static final BorderRadius roundedXl = BorderRadius.circular(radiusXl);
  static final BorderRadius roundedFull = BorderRadius.circular(radiusFull);

  // Elevation Shadows from DESIGN.md
  static const List<BoxShadow> elevationLevel1 = [
    BoxShadow(
      color: Color.fromRGBO(15, 23, 42, 0.04),
      offset: Offset(0, 1),
      blurRadius: 3,
    ),
    BoxShadow(
      color: Color.fromRGBO(15, 23, 42, 0.02),
      offset: Offset(0, 1),
      blurRadius: 2,
    ),
  ];

  static const List<BoxShadow> elevationLevel2 = [
    BoxShadow(
      color: Color.fromRGBO(15, 23, 42, 0.08),
      offset: Offset(0, 8),
      blurRadius: 24,
      spreadRadius: -4,
    ),
    BoxShadow(
      color: Color.fromRGBO(15, 23, 42, 0.03),
      offset: Offset(0, 4),
      blurRadius: 8,
      spreadRadius: -2,
    ),
  ];

  static const List<BoxShadow> elevationLevel3 = [
    BoxShadow(
      color: Color.fromRGBO(15, 23, 42, 0.16),
      offset: Offset(0, 20),
      blurRadius: 32,
      spreadRadius: -8,
    ),
  ];
}
