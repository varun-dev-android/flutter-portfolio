import 'package:flutter/widgets.dart';

/// Named breakpoints used across the site.
enum DeviceKind { mobile, tablet, desktop, wide }

/// Responsive helpers built on [MediaQuery] and [LayoutBuilder].
///
/// Every section sizes itself from these helpers rather than hard-coded pixel
/// values, so the layout stays correct from a 360px phone up to a 2560px
/// display.
class Responsive {
  const Responsive._();

  static const double mobileMax = 700;
  static const double tabletMax = 1024;
  static const double desktopMax = 1440;

  /// Maximum width of the readable content column.
  static const double maxContentWidth = 1180;

  static DeviceKind kindOf(double width) {
    if (width <= mobileMax) return DeviceKind.mobile;
    if (width <= tabletMax) return DeviceKind.tablet;
    if (width <= desktopMax) return DeviceKind.desktop;
    return DeviceKind.wide;
  }

  static DeviceKind of(BuildContext context) =>
      kindOf(MediaQuery.sizeOf(context).width);

  static bool isMobile(BuildContext context) =>
      of(context) == DeviceKind.mobile;

  static bool isTablet(BuildContext context) =>
      of(context) == DeviceKind.tablet;

  /// True for tablet and below — the point where the nav collapses to a drawer
  /// and multi-column layouts stack.
  static bool isCompact(BuildContext context) =>
      MediaQuery.sizeOf(context).width <= tabletMax;

  static bool isDesktop(BuildContext context) =>
      MediaQuery.sizeOf(context).width > tabletMax;

  /// Width below which the horizontal nav-link row is swapped for the drawer.
  ///
  /// Higher than [tabletMax] because the bar carries eight links plus a
  /// wordmark and two buttons — it runs out of room before the rest of the
  /// layout does. The drawer and the menu button both read this single value
  /// so they can never disagree about which nav is active.
  static const double navCollapseWidth = 1180;

  static bool usesDrawerNav(BuildContext context) =>
      MediaQuery.sizeOf(context).width <= navCollapseWidth;

  /// Picks one of four values based on the current breakpoint, falling back to
  /// the nearest smaller value when a larger one is omitted.
  static T value<T>(
    BuildContext context, {
    required T mobile,
    T? tablet,
    T? desktop,
    T? wide,
  }) {
    switch (of(context)) {
      case DeviceKind.mobile:
        return mobile;
      case DeviceKind.tablet:
        return tablet ?? mobile;
      case DeviceKind.desktop:
        return desktop ?? tablet ?? mobile;
      case DeviceKind.wide:
        return wide ?? desktop ?? tablet ?? mobile;
    }
  }

  /// Horizontal page gutter for the current breakpoint.
  static double gutter(BuildContext context) => value<double>(
        context,
        mobile: 20,
        tablet: 40,
        desktop: 64,
        wide: 80,
      );

  /// Vertical padding applied between major sections.
  static double sectionSpacing(BuildContext context) => value<double>(
        context,
        mobile: 72,
        tablet: 96,
        desktop: 120,
      );

  /// Number of grid columns for card grids at the current breakpoint.
  static int gridColumns(
    BuildContext context, {
    int mobile = 1,
    int tablet = 2,
    int desktop = 3,
    int? wide,
  }) =>
      value<int>(
        context,
        mobile: mobile,
        tablet: tablet,
        desktop: desktop,
        wide: wide ?? desktop,
      );
}
