import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import 'phone_screens.dart';

/// A real, interactive Flutter app running inside a drawn phone.
///
/// Everything on the screen is live widgets — tabs, a swipeable carousel, a
/// nested [Navigator] with Hero transitions, an animated chat — so the hero
/// demonstrates the work instead of describing it.
///
/// Until the visitor touches it, the phone tours its own tabs so a reader who
/// never interacts still sees every screen. The first pointer-down hands
/// control over for good.
///
/// The phone is laid out at a fixed design size and scaled to fit, so its
/// contents look identical on a 360px phone and a 2560px monitor. No screen
/// inside it scrolls vertically, which means a vertical swipe or mouse wheel
/// over the phone still scrolls the page instead of getting trapped.
class LivePhoneDemo extends StatefulWidget {
  const LivePhoneDemo({super.key, this.maxWidth = 330});

  /// Upper bound for the rendered width of the device.
  final double maxWidth;

  @override
  State<LivePhoneDemo> createState() => _LivePhoneDemoState();
}

class _LivePhoneDemoState extends State<LivePhoneDemo> {
  static const Duration _tourStep = Duration(milliseconds: 4200);

  int _tab = 0;
  bool _touring = true;
  Timer? _tour;

  @override
  void initState() {
    super.initState();
    _tour = Timer.periodic(_tourStep, (_) {
      if (!mounted || !_touring) return;
      setState(() => _tab = (_tab + 1) % PhoneTab.values.length);
    });
  }

  @override
  void dispose() {
    _tour?.cancel();
    super.dispose();
  }

  void _takeOver() {
    if (!_touring) return;
    _tour?.cancel();
    setState(() => _touring = false);
  }

  void _select(int index) => setState(() => _tab = index);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.maxWidth.isFinite
            ? constraints.maxWidth.clamp(0.0, widget.maxWidth)
            : widget.maxWidth;
        final double height = width * PhoneMetrics.deviceAspect;

        return Listener(
          onPointerDown: (_) => _takeOver(),
          child: SizedBox(
            width: width,
            height: height,
            child: FittedBox(
              child: SizedBox(
                width: PhoneMetrics.deviceWidth,
                height: PhoneMetrics.deviceHeight,
                child: _DeviceFrame(
                  child: PhoneApp(
                    tab: _tab,
                    touring: _touring,
                    onTabSelected: _select,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// The physical phone: bezel, side buttons, camera island and glare.
class _DeviceFrame extends StatelessWidget {
  const _DeviceFrame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    const double r = PhoneMetrics.cornerRadius;

    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        // Side buttons sit just outside the body.
        for (final (double top, double h, bool left) in <(double, double, bool)>[
          (118, 30, true),
          (164, 52, true),
          (226, 52, true),
          (176, 78, false),
        ])
          Positioned(
            top: top,
            left: left ? -2.5 : null,
            right: left ? null : -2.5,
            child: Container(
              width: 4,
              height: h,
              decoration: BoxDecoration(
                color: const Color(0xFF2A3242),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        // Body.
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(r),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[Color(0xFF3A4458), Color(0xFF0B0F17)],
              ),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: AppColors.flutterBlue
                      .withValues(alpha: isDark ? 0.35 : 0.22),
                  blurRadius: 60,
                  spreadRadius: -6,
                  offset: const Offset(0, 24),
                ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.45),
                  blurRadius: 30,
                  offset: const Offset(0, 16),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(2),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: const Color(0xFF05070C),
                  borderRadius: BorderRadius.circular(r - 2),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(PhoneMetrics.bezel - 2),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(
                      r - PhoneMetrics.bezel,
                    ),
                    child: child,
                  ),
                ),
              ),
            ),
          ),
        ),
        // Camera island.
        Positioned(
          top: PhoneMetrics.bezel + 9,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              width: 92,
              height: 26,
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(14),
              ),
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 10),
              child: Container(
                width: 9,
                height: 9,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFF1B2333),
                ),
              ),
            ),
          ),
        ),
        // Glass glare, ignored by hit testing.
        Positioned.fill(
          child: IgnorePointer(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(r),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: const Alignment(0.2, 0.1),
                    colors: <Color>[
                      Colors.white.withValues(alpha: 0.07),
                      Colors.white.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
