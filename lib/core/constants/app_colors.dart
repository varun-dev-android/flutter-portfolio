import 'package:flutter/material.dart';

/// Central colour palette for the portfolio.
///
/// A violet-to-rose brand with a mint accent over soft lavender neutrals, so
/// the light and dark themes feel like two halves of one system rather than
/// two designs.
class AppColors {
  const AppColors._();

  // ---------------------------------------------------------------------
  // Brand — a polished violet-to-rose palette with a mint accent.
  // ---------------------------------------------------------------------

  /// Primary brand violet.
  static const Color brand = Color(0xFF7C3AED);

  /// Lighter lavender used for gradients and dark-mode accents.
  static const Color brandLight = Color(0xFFA78BFA);

  /// Deep plum used as the darkest brand stop.
  static const Color brandDeep = Color(0xFF5B21B6);

  /// Rose accent paired with the violet in gradients and highlights.
  static const Color brandAccent = Color(0xFFEC4899);

  /// Fresh mint for "open to work" and success states.
  static const Color accentMint = Color(0xFF2DD4A7);

  /// Warm peach used sparingly as a third accent.
  static const Color accentPeach = Color(0xFFFB923C);

  // ---------------------------------------------------------------------
  // Light theme neutrals (soft lavender-white)
  // ---------------------------------------------------------------------

  static const Color lightBackground = Color(0xFFFAF8FF);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceAlt = Color(0xFFF3EEFF);
  static const Color lightBorder = Color(0xFFE7DFF6);
  static const Color lightTextPrimary = Color(0xFF1C1530);
  static const Color lightTextSecondary = Color(0xFF5E5873);

  // ---------------------------------------------------------------------
  // Dark theme neutrals (deep plum, not navy)
  // ---------------------------------------------------------------------

  static const Color darkBackground = Color(0xFF0E0A18);
  static const Color darkSurface = Color(0xFF161026);
  static const Color darkSurfaceAlt = Color(0xFF1E1733);
  static const Color darkBorder = Color(0xFF2E2547);
  static const Color darkTextPrimary = Color(0xFFF3EEFF);
  static const Color darkTextSecondary = Color(0xFFA59CBF);

  // ---------------------------------------------------------------------
  // Gradients
  // ---------------------------------------------------------------------

  /// Primary call-to-action gradient.
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [brand, brandAccent],
  );

  /// Gradient used behind headline text on dark backgrounds.
  static const LinearGradient headlineGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [Color(0xFFC4B5FD), Color(0xFFF0ABFC), Color(0xFFFDA4AF)],
  );

  /// Darker headline gradient for light backgrounds.
  ///
  /// The dark-mode stops are bright by design; painted onto a white surface
  /// they fall below a readable contrast ratio, so light mode gets its own
  /// deeper ramp rather than reusing them.
  static const LinearGradient headlineGradientLight = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [brandDeep, brand, Color(0xFFDB2777)],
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
