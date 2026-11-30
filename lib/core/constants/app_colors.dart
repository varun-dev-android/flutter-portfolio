import 'package:flutter/material.dart';

/// Central colour palette for the portfolio.
///
/// A coral-rose brand with peach and mint accents over soft cream neutrals, so
/// the light and dark themes feel like two halves of one system rather than
/// two designs.
class AppColors {
  const AppColors._();

  // ---------------------------------------------------------------------
  // Brand — warm coral-rose with a peach accent and a mint success colour.
  // ---------------------------------------------------------------------

  /// Primary brand coral-rose.
  static const Color brand = Color(0xFFE11D48);

  /// Lighter rose used for gradients and dark-mode accents.
  static const Color brandLight = Color(0xFFFB7185);

  /// Deep rose used as the darkest brand stop.
  static const Color brandDeep = Color(0xFFBE123C);

  /// Peach accent paired with the coral in gradients and highlights.
  static const Color brandAccent = Color(0xFFFB923C);

  /// Fresh mint for "open to work" and success states.
  static const Color accentMint = Color(0xFF2DD4A7);

  /// Soft apricot used sparingly as a third accent.
  static const Color accentPeach = Color(0xFFFDBA74);

  /// Deep espresso for the occasional dark band and the footer.
  static const Color espresso = Color(0xFF2A1719);

  // ---------------------------------------------------------------------
  // Light theme neutrals (soft cream)
  // ---------------------------------------------------------------------

  static const Color lightBackground = Color(0xFFFFF9F7);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceAlt = Color(0xFFFFF1EE);
  static const Color lightBorder = Color(0xFFF4E1DE);
  static const Color lightTextPrimary = Color(0xFF24161A);
  static const Color lightTextSecondary = Color(0xFF6B5157);

  // ---------------------------------------------------------------------
  // Dark theme neutrals (deep wine, not navy)
  // ---------------------------------------------------------------------

  static const Color darkBackground = Color(0xFF160C0F);
  static const Color darkSurface = Color(0xFF20131A);
  static const Color darkSurfaceAlt = Color(0xFF2A1820);
  static const Color darkBorder = Color(0xFF3D2630);
  static const Color darkTextPrimary = Color(0xFFFFF1F2);
  static const Color darkTextSecondary = Color(0xFFC4A7AE);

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
    colors: [Color(0xFFFDA4AF), Color(0xFFFDBA74), Color(0xFFFDE68A)],
  );

  /// Darker headline gradient for light backgrounds.
  ///
  /// The dark-mode stops are bright by design; painted onto a white surface
  /// they fall below a readable contrast ratio, so light mode gets its own
  /// deeper ramp rather than reusing them.
  static const LinearGradient headlineGradientLight = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [brandDeep, brand, Color(0xFFEA580C)],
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
