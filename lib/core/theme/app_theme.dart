import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// Builds the light and dark [ThemeData] used by the portfolio.
///
/// Both themes share the same typographic scale and shape language; only the
/// colour roles change, which keeps the design coherent across modes.
class AppTheme {
  const AppTheme._();

  static const String displayFont = 'Sora';
  static const String bodyFont = 'Inter';

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final bool isDark = brightness == Brightness.dark;

    final Color background =
        isDark ? AppColors.darkBackground : AppColors.lightBackground;
    final Color surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final Color textPrimary =
        isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final Color textSecondary =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final Color border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final Color primary = isDark ? AppColors.flutterSky : AppColors.flutterBlue;

    final ColorScheme scheme = ColorScheme(
      brightness: brightness,
      primary: primary,
      onPrimary: isDark ? const Color(0xFF04121F) : Colors.white,
      secondary: AppColors.dartTeal,
      onSecondary: const Color(0xFF04121F),
      tertiary: AppColors.accentMint,
      onTertiary: const Color(0xFF04121F),
      error: const Color(0xFFE5484D),
      onError: Colors.white,
      surface: surface,
      onSurface: textPrimary,
      surfaceContainerHighest:
          isDark ? AppColors.darkSurfaceAlt : AppColors.lightSurfaceAlt,
      onSurfaceVariant: textSecondary,
      outline: border,
      outlineVariant: border,
      shadow: Colors.black,
      scrim: Colors.black,
      inverseSurface: isDark ? AppColors.lightSurface : AppColors.darkSurface,
      onInverseSurface: isDark ? AppColors.lightTextPrimary : AppColors.darkTextPrimary,
      inversePrimary: isDark ? AppColors.flutterNavy : AppColors.flutterSky,
    );

    final TextTheme text = _textTheme(textPrimary, textSecondary);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      canvasColor: background,
      fontFamily: bodyFont,
      textTheme: text,
      dividerTheme: DividerThemeData(color: border, thickness: 1, space: 1),
      iconTheme: IconThemeData(color: textSecondary, size: 20),
      // A single, quiet page-transition style; the site is a one-page scroll so
      // route transitions are rare.
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: isDark ? AppColors.lightTextPrimary : AppColors.darkSurface,
          borderRadius: BorderRadius.circular(8),
        ),
        textStyle: TextStyle(
          fontFamily: bodyFont,
          fontSize: 12,
          color: isDark ? AppColors.lightSurface : AppColors.darkTextPrimary,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark
            ? Colors.white.withValues(alpha: 0.04)
            : Colors.white.withValues(alpha: 0.85),
        hintStyle: text.bodyMedium?.copyWith(color: textSecondary),
        labelStyle: text.bodyMedium?.copyWith(color: textSecondary),
        floatingLabelStyle: text.bodyMedium?.copyWith(color: primary),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
        border: _inputBorder(border),
        enabledBorder: _inputBorder(border),
        focusedBorder: _inputBorder(primary, width: 1.6),
        errorBorder: _inputBorder(scheme.error),
        focusedErrorBorder: _inputBorder(scheme.error, width: 1.6),
        errorStyle: text.bodySmall?.copyWith(color: scheme.error),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark ? AppColors.darkSurfaceAlt : AppColors.lightTextPrimary,
        contentTextStyle: TextStyle(
          fontFamily: bodyFont,
          color: AppColors.darkTextPrimary,
          fontWeight: FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  static OutlineInputBorder _inputBorder(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  /// Typographic scale — [displayFont] for headings, [bodyFont] for prose.
  static TextTheme _textTheme(Color primary, Color secondary) {
    return TextTheme(
      displayLarge: TextStyle(
        fontFamily: displayFont,
        fontSize: 64,
        height: 1.08,
        fontWeight: FontWeight.w700,
        letterSpacing: -1.8,
        color: primary,
      ),
      displayMedium: TextStyle(
        fontFamily: displayFont,
        fontSize: 48,
        height: 1.12,
        fontWeight: FontWeight.w700,
        letterSpacing: -1.2,
        color: primary,
      ),
      displaySmall: TextStyle(
        fontFamily: displayFont,
        fontSize: 36,
        height: 1.18,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.8,
        color: primary,
      ),
      headlineMedium: TextStyle(
        fontFamily: displayFont,
        fontSize: 28,
        height: 1.24,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.4,
        color: primary,
      ),
      headlineSmall: TextStyle(
        fontFamily: displayFont,
        fontSize: 22,
        height: 1.3,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
        color: primary,
      ),
      titleLarge: TextStyle(
        fontFamily: bodyFont,
        fontSize: 18,
        height: 1.4,
        fontWeight: FontWeight.w600,
        color: primary,
      ),
      titleMedium: TextStyle(
        fontFamily: bodyFont,
        fontSize: 16,
        height: 1.45,
        fontWeight: FontWeight.w600,
        color: primary,
      ),
      bodyLarge: TextStyle(
        fontFamily: bodyFont,
        fontSize: 17,
        height: 1.7,
        fontWeight: FontWeight.w400,
        color: secondary,
      ),
      bodyMedium: TextStyle(
        fontFamily: bodyFont,
        fontSize: 15,
        height: 1.68,
        fontWeight: FontWeight.w400,
        color: secondary,
      ),
      bodySmall: TextStyle(
        fontFamily: bodyFont,
        fontSize: 13,
        height: 1.55,
        fontWeight: FontWeight.w400,
        color: secondary,
      ),
      labelLarge: TextStyle(
        fontFamily: bodyFont,
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
        color: primary,
      ),
      labelMedium: TextStyle(
        fontFamily: bodyFont,
        fontSize: 12.5,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.6,
        color: secondary,
      ),
    );
  }
}
