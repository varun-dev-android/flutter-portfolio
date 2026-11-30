import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

/// Slow, ambient gradient blobs painted behind the page.
///
/// This is the site's only continuous animation. It runs at a very low
/// frequency (a full cycle takes 30 seconds) and is painted with a single
/// [CustomPaint] rather than stacked blurred widgets, which keeps it cheap
/// enough to leave running without affecting scroll performance.
class AuroraBackground extends StatefulWidget {
  const AuroraBackground({super.key, this.child});

  final Widget? child;

  @override
  State<AuroraBackground> createState() => _AuroraBackgroundState();
}

class _AuroraBackgroundState extends State<AuroraBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 30),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Stack(
      children: <Widget>[
        Positioned.fill(
          child: RepaintBoundary(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (BuildContext context, _) {
                return CustomPaint(
                  painter: _AuroraPainter(
                    t: _controller.value,
                    isDark: isDark,
                  ),
                );
              },
            ),
          ),
        ),
        if (widget.child != null) Positioned.fill(child: widget.child!),
      ],
    );
  }
}

class _AuroraPainter extends CustomPainter {
  const _AuroraPainter({required this.t, required this.isDark});

  /// Normalised animation position, 0..1.
  final double t;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final double tau = math.pi * 2;

    // Three blobs on independent orbits, drifting slowly around the viewport.
    _blob(
      canvas,
      size,
      center: Offset(
        size.width * (0.18 + 0.08 * math.sin(t * tau)),
        size.height * (0.14 + 0.06 * math.cos(t * tau)),
      ),
      radius: size.shortestSide * 0.55,
      color: AppColors.brand,
      opacity: isDark ? 0.20 : 0.22,
    );

    _blob(
      canvas,
      size,
      center: Offset(
        size.width * (0.85 + 0.07 * math.cos(t * tau + 1.2)),
        size.height * (0.30 + 0.09 * math.sin(t * tau + 1.2)),
      ),
      radius: size.shortestSide * 0.48,
      color: AppColors.brandAccent,
      opacity: isDark ? 0.16 : 0.18,
    );

    _blob(
      canvas,
      size,
      center: Offset(
        size.width * (0.55 + 0.10 * math.sin(t * tau + 2.4)),
        size.height * (0.88 + 0.05 * math.cos(t * tau + 2.4)),
      ),
      radius: size.shortestSide * 0.52,
      color: AppColors.accentMint,
      opacity: isDark ? 0.12 : 0.17,
    );

    // Warm peach drifting through the middle of the page.
    _blob(
      canvas,
      size,
      center: Offset(
        size.width * (0.30 + 0.12 * math.cos(t * tau + 3.6)),
        size.height * (0.55 + 0.08 * math.sin(t * tau + 3.6)),
      ),
      radius: size.shortestSide * 0.42,
      color: AppColors.accentPeach,
      opacity: isDark ? 0.08 : 0.11,
    );
  }

  void _blob(
    Canvas canvas,
    Size size, {
    required Offset center,
    required double radius,
    required Color color,
    required double opacity,
  }) {
    final Paint paint = Paint()
      ..shader = RadialGradient(
        colors: <Color>[
          color.withValues(alpha: opacity),
          color.withValues(alpha: 0),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius));

    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(_AuroraPainter oldDelegate) =>
      oldDelegate.t != t || oldDelegate.isDark != isDark;
}

/// Faint dot grid drawn behind the hero for a subtle technical texture.
class DotGridBackground extends StatelessWidget {
  const DotGridBackground({super.key, this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final Color dot = Theme.of(context)
        .colorScheme
        .onSurfaceVariant
        .withValues(alpha: Theme.of(context).brightness == Brightness.dark ? 0.10 : 0.14);

    return CustomPaint(
      painter: _DotGridPainter(color: dot),
      child: child,
    );
  }
}

class _DotGridPainter extends CustomPainter {
  const _DotGridPainter({required this.color});

  final Color color;

  static const double _spacing = 32;
  static const double _radius = 1.1;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()..color = color;

    for (double y = _spacing / 2; y < size.height; y += _spacing) {
      // Fade the grid out toward the bottom so it never fights the content.
      final double fade = 1 - (y / size.height).clamp(0.0, 1.0);
      paint.color = color.withValues(alpha: color.a * fade);
      for (double x = _spacing / 2; x < size.width; x += _spacing) {
        canvas.drawCircle(Offset(x, y), _radius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DotGridPainter oldDelegate) => oldDelegate.color != color;
}
