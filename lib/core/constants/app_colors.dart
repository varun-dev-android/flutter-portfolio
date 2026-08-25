import 'package:flutter/material.dart';

/// Central colour palette for the portfolio.
///
/// The palette is inspired by Flutter's own brand colours (the "Flutter blue"
/// family) and extended with a deep navy neutral ramp so that the light and
/// dark themes feel like two halves of one system rather than two designs.
class AppColors {
  const AppColors._();

  // ---------------------------------------------------------------------
  // Brand
  // ---------------------------------------------------------------------

  /// Flutter's primary brand blue.
  static const Color flutterBlue = Color(0xFF027DFD);

  /// Lighter "sky" tint used for gradients and dark-mode accents.
  static const Color flutterSky = Color(0xFF42A5F5);

  /// Deep navy used as the darkest brand stop.
  static const Color flutterNavy = Color(0xFF0553B1);

  /// Secondary accent — Dart's teal — used sparingly for highlights.
  static const Color dartTeal = Color(0xFF13B9FD);

  /// Warm accent for "open to work" / success states.
  static const Color accentMint = Color(0xFF2DD4A7);

  // ---------------------------------------------------------------------
  // Light theme neutrals
  // ---------------------------------------------------------------------

  static const Color lightBackground = Color(0xFFF7F9FC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceAlt = Color(0xFFEEF3F9);
  static const Color lightBorder = Color(0xFFDCE4EE);
  static const Color lightTextPrimary = Color(0xFF0B1B2B);
  static const Color lightTextSecondary = Color(0xFF546881);

  // ---------------------------------------------------------------------
  // Dark theme neutrals
  // ---------------------------------------------------------------------

  static const Color darkBackground = Color(0xFF070B14);
  static const Color darkSurface = Color(0xFF0E1422);
  static const Color darkSurfaceAlt = Color(0xFF141C2E);
  static const Color darkBorder = Color(0xFF223049);
  static const Color darkTextPrimary = Color(0xFFEAF1FB);
  static const Color darkTextSecondary = Color(0xFF93A4BC);

  // ---------------------------------------------------------------------
  // Gradients
  // ---------------------------------------------------------------------

  /// Primary call-to-action gradient.
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [flutterBlue, dartTeal],
  );

  /// Gradient used behind headline text on dark backgrounds.
  static const LinearGradient headlineGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [flutterSky, dartTeal, accentMint],
  );

  /// Darker headline gradient for light backgrounds.
  ///
  /// The dark-mode stops are bright by design; painted onto a white surface
  /// they fall below a readable contrast ratio, so light mode gets its own
  /// deeper ramp rather than reusing them.
  static const LinearGradient headlineGradientLight = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [flutterNavy, flutterBlue, Color(0xFF0E8F76)],
  );

  /// Picks the headline gradient that reads correctly on [brightness].
  static LinearGradient headlineGradientFor(Brightness brightness) =>
      brightness == Brightness.dark
          ? headlineGradient
          : headlineGradientLight;

  /// Mint accent, darkened for light backgrounds where the bright mint used
  /// in dark mode would be nearly illegible.
  static const Color accentMintDeep = Color(0xFF0E8F76);

  static Color accentMintFor(Brightness brightness) =>
      brightness == Brightness.dark ? accentMint : accentMintDeep;
}
