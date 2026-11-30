import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// A few small SVG icons that wander slowly around the viewport behind the
/// page content, each on its own looping path with a gentle spin.
///
/// One controller drives all of them, the layer ignores pointers and sits in
/// a [RepaintBoundary], so it costs one cheap repaint per frame and never
/// gets in the way of scrolling or clicks. Hidden under reduced motion.
class RoamingDecor extends StatefulWidget {
  const RoamingDecor({super.key});

  @override
  State<RoamingDecor> createState() => _RoamingDecorState();
}

/// One wandering icon: a Lissajous path across the viewport.
class _Rover {
  const _Rover({
    required this.asset,
    required this.size,
    required this.fx,
    required this.fy,
    required this.phase,
    required this.spin,
    required this.opacity,
  });

  final String asset;

  /// Edge length in logical pixels on wide screens.
  final double size;

  /// Whole-number frequencies keep the path seamless when the loop restarts.
  final int fx;
  final int fy;

  /// Offset into the path, so the icons start in different places.
  final double phase;

  /// Turns per loop; negative spins the other way.
  final int spin;

  final double opacity;
}

class _RoamingDecorState extends State<RoamingDecor>
    with SingleTickerProviderStateMixin {
  static const List<_Rover> _rovers = <_Rover>[
    _Rover(
      asset: 'assets/decor/flutter.svg',
      size: 64,
      fx: 1,
      fy: 2,
      phase: 0.1,
      spin: 1,
      opacity: 0.38,
    ),
    _Rover(
      asset: 'assets/decor/rocket.svg',
      size: 58,
      fx: 2,
      fy: 1,
      phase: 1.9,
      spin: -1,
      opacity: 0.34,
    ),
    _Rover(
      asset: 'assets/decor/code.svg',
      size: 56,
      fx: 1,
      fy: 3,
      phase: 3.4,
      spin: 1,
      opacity: 0.34,
    ),
    _Rover(
      asset: 'assets/decor/phone.svg',
      size: 60,
      fx: 3,
      fy: 2,
      phase: 4.8,
      spin: -1,
      opacity: 0.34,
    ),
  ];

  /// A full loop takes this long, so each icon crosses the screen slowly.
  late final AnimationController _loop = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 90),
  )..repeat();

  @override
  void dispose() {
    _loop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.of(context).disableAnimations) {
      return const SizedBox.shrink();
    }

    return IgnorePointer(
      child: RepaintBoundary(
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final Size area = constraints.biggest;
            final double scale = area.width < 700 ? 0.7 : 1;

            return AnimatedBuilder(
              animation: _loop,
              builder: (BuildContext context, _) {
                final double a = _loop.value * math.pi * 2;
                return Stack(
                  children: <Widget>[
                    for (final _Rover r in _rovers)
                      _place(r, a, area, scale),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _place(_Rover r, double a, Size area, double scale) {
    final double size = r.size * scale;
    // Map sin/cos (-1..1) onto the viewport, keeping the icon fully inside.
    final double x =
        (area.width - size) * (0.5 + 0.46 * math.sin(r.fx * a + r.phase));
    final double y = (area.height - size) *
        (0.5 + 0.44 * math.cos(r.fy * a + r.phase * 1.3));
    // A slow spin plus a little wobble so the motion feels hand-drawn.
    final double angle = r.spin * a + 0.25 * math.sin(a * 3 + r.phase);

    return Positioned(
      left: x,
      top: y,
      width: size,
      height: size,
      child: Opacity(
        opacity: r.opacity,
        child: Transform.rotate(
          angle: angle,
          child: SvgPicture.asset(r.asset),
        ),
      ),
    );
  }
}
