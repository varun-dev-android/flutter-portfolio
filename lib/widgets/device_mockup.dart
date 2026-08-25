import 'dart:async';

import 'package:flutter/material.dart';

import '../data/models.dart';

/// A generated phone mockup for a project card.
///
/// Real screenshots are preferred: if [Project.imageAsset] is set the image is
/// shown inside the same device frame. When it is not, an abstract app-shell
/// mockup is drawn from the project's own accent colour and icon — which keeps
/// the grid visually complete without shipping placeholder stock imagery.
class DeviceMockup extends StatelessWidget {
  const DeviceMockup({
    super.key,
    required this.project,
    this.height = 260,
    this.isHovered = false,
  });

  final Project project;
  final double height;

  /// Driven by the parent card so the mockup reacts to card hover.
  final bool isHovered;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;

    return SizedBox(
      height: height,
      width: double.infinity,
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(19)),
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            // Ambient wash behind the device, tinted with the project accent.
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: <Color>[
                    project.accent.withValues(alpha: isDark ? 0.30 : 0.20),
                    project.accent.withValues(alpha: isDark ? 0.08 : 0.06),
                  ],
                ),
              ),
            ),
            // Soft radial glow that intensifies on hover.
            AnimatedOpacity(
              duration: const Duration(milliseconds: 300),
              opacity: isHovered ? 1 : 0.55,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0, -0.4),
                    radius: 0.9,
                    colors: <Color>[
                      project.accent.withValues(alpha: 0.32),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            // The artwork itself — lifts slightly when the card is hovered.
            Align(
              alignment: Alignment.bottomCenter,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 320),
                curve: Curves.easeOut,
                transform:
                    Matrix4.translationValues(0, isHovered ? 12 : 22, 0),
                child: _showcase(context, isDark),
              ),
            ),
            // Slide indicator for projects with more than one screenshot.
            if (project.screenshots.length > 1)
              Positioned(
                right: 12,
                top: 12,
                child: _SlideCount(
                  total: project.screenshots.length,
                  accent: project.accent,
                  isHovered: isHovered,
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// The artwork shown inside the card header.
  ///
  /// Store marketing graphics already contain a device mockup and branding of
  /// their own, so framing them again would nest a phone inside a phone —
  /// those are shown as a free-standing poster. Raw in-app screenshots get
  /// the drawn phone body. With nothing supplied, the generated shell stands
  /// in so the grid still reads as complete.
  Widget _showcase(BuildContext context, bool isDark) {
    final double artHeight = height * 0.86;

    if (!project.hasScreenshots) {
      return _PhoneFrame(
        height: artHeight,
        isDark: isDark,
        child: _GeneratedAppShell(project: project),
      );
    }

    final Widget image = _ScreenshotCycler(
      assets: project.screenshots,
      isHovered: isHovered,
      fallback: _GeneratedAppShell(project: project),
    );

    switch (project.showcaseStyle) {
      case ShowcaseStyle.deviceFrame:
        return _PhoneFrame(height: artHeight, isDark: isDark, child: image);

      case ShowcaseStyle.poster:
        // Portrait store graphic, sized by height so it is never cropped.
        return Container(
          height: artHeight,
          width: artHeight * (9 / 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.38),
                blurRadius: 26,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: image,
          ),
        );
    }
  }
}

/// Cross-fades through a project's screenshots while the card is hovered, and
/// rests on the first one otherwise.
///
/// Nothing animates until the pointer is over the card, so a grid of projects
/// sits still until the reader shows interest in one of them.
class _ScreenshotCycler extends StatefulWidget {
  const _ScreenshotCycler({
    required this.assets,
    required this.isHovered,
    required this.fallback,
  });

  final List<String> assets;
  final bool isHovered;

  /// Drawn if an asset fails to load, instead of a broken-image box.
  final Widget fallback;

  @override
  State<_ScreenshotCycler> createState() => _ScreenshotCyclerState();
}

class _ScreenshotCyclerState extends State<_ScreenshotCycler> {
  static const Duration _interval = Duration(milliseconds: 1600);

  /// Target decode width in pixels — roughly the widest the showcase is ever
  /// drawn, at a 3x device pixel ratio.
  static const int _decodeWidth = 400;

  Timer? _timer;
  int _index = 0;

  @override
  void didUpdateWidget(_ScreenshotCycler oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isHovered != oldWidget.isHovered) {
      widget.isHovered ? _start() : _stop();
    }
  }

  void _start() {
    if (widget.assets.length < 2 || _timer != null) return;
    _timer = Timer.periodic(_interval, (_) {
      if (!mounted) return;
      setState(() => _index = (_index + 1) % widget.assets.length);
    });
  }

  /// Returns to the first screenshot so every card looks the same at rest.
  void _stop() {
    _timer?.cancel();
    _timer = null;
    if (mounted && _index != 0) setState(() => _index = 0);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 420),
      child: Image.asset(
        widget.assets[_index],
        key: ValueKey<String>(widget.assets[_index]),
        fit: BoxFit.cover,
        // These are ~600px wide but are drawn around 120pt. At the default
        // filter quality a downscale that steep samples without mipmaps and
        // the result looks blurred, so decode nearer the display size and ask
        // for the higher-quality filter.
        cacheWidth: _decodeWidth,
        filterQuality: FilterQuality.medium,
        errorBuilder: (BuildContext c, Object e, StackTrace? st) =>
            widget.fallback,
        // Screenshots are fetched and decoded asynchronously on the web.
        // Without a placeholder the showcase would be an empty rectangle
        // until they arrive, so stand the generated shell in and fade the
        // real image over it once it is ready.
        frameBuilder: (
          BuildContext context,
          Widget child,
          int? frame,
          bool wasSynchronouslyLoaded,
        ) {
          if (wasSynchronouslyLoaded) return child;
          return Stack(
            fit: StackFit.expand,
            children: <Widget>[
              if (frame == null) widget.fallback,
              AnimatedOpacity(
                opacity: frame == null ? 0 : 1,
                duration: const Duration(milliseconds: 320),
                curve: Curves.easeOut,
                child: child,
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Small "1 / 5" style marker showing how many screenshots a card holds.
class _SlideCount extends StatelessWidget {
  const _SlideCount({
    required this.total,
    required this.accent,
    required this.isHovered,
  });

  final int total;
  final Color accent;
  final bool isHovered;

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 260),
      opacity: isHovered ? 1 : 0.7,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          color: Colors.black.withValues(alpha: 0.42),
          border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(Icons.photo_library_outlined, size: 11, color: accent),
            const SizedBox(width: 5),
            Text(
              '$total',
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Rounded phone body with a bezel, notch and screen slot.
class _PhoneFrame extends StatelessWidget {
  const _PhoneFrame({
    required this.child,
    required this.height,
    required this.isDark,
  });

  final Widget child;
  final double height;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    // 9:19.5 — a modern phone aspect ratio.
    final double width = height * (9 / 19.5);

    return Container(
      height: height,
      width: width,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1B2436) : const Color(0xFF20293B),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.36),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(21),
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            child,
            // Notch / pill cutout.
            Align(
              alignment: Alignment.topCenter,
              child: Container(
                margin: const EdgeInsets.only(top: 7),
                width: width * 0.28,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Abstract in-app UI drawn from the project's accent colour: a header block,
/// a feature tile and a few list rows. Suggests the app without pretending to
/// be a real screenshot.
///
/// Every dimension is expressed as a fraction of the frame height rather than
/// a fixed pixel value, so the mock keeps its proportions — and cannot
/// overflow — at any mockup size the grid asks for.
class _GeneratedAppShell extends StatelessWidget {
  const _GeneratedAppShell({required this.project});

  final Project project;

  /// Height the fixed values below were originally tuned against.
  static const double _designHeight = 198;

  @override
  Widget build(BuildContext context) {
    final Color accent = project.accent;

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double h = constraints.maxHeight;
        // Scale every spacing and block size with the frame.
        final double k =
            (h.isFinite ? h : _designHeight) / _designHeight;
        double s(double value) => value * k;

        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[
                Color.lerp(accent, const Color(0xFF0B1220), 0.30)!,
                const Color(0xFF0B1220),
              ],
            ),
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(s(9), s(20), s(9), s(10)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                // App bar: icon badge + title bar.
                Row(
                  children: <Widget>[
                    Container(
                      width: s(18),
                      height: s(18),
                      decoration: BoxDecoration(
                        color: accent,
                        borderRadius: BorderRadius.circular(s(6)),
                      ),
                      child: Icon(
                        project.icon,
                        size: s(11),
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(width: s(6)),
                    Expanded(
                      child: _bar(0.62, accent.withValues(alpha: 0.9), s(5)),
                    ),
                  ],
                ),
                SizedBox(height: s(12)),
                // Hero tile.
                Container(
                  height: s(40),
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: <Color>[
                        accent.withValues(alpha: 0.85),
                        accent.withValues(alpha: 0.38),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(s(8)),
                  ),
                ),
                SizedBox(height: s(10)),
                // Content rows. Flexible so the block yields first if the
                // frame is shorter than the proportions expect.
                Flexible(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      for (int i = 0; i < 3; i++)
                        Flexible(
                          child: Padding(
                            padding: EdgeInsets.only(bottom: s(8)),
                            child: Row(
                              children: <Widget>[
                                Container(
                                  width: s(14),
                                  height: s(14),
                                  decoration: BoxDecoration(
                                    color:
                                        Colors.white.withValues(alpha: 0.16),
                                    borderRadius: BorderRadius.circular(s(4)),
                                  ),
                                ),
                                SizedBox(width: s(6)),
                                Expanded(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      _bar(
                                        1.0,
                                        Colors.white.withValues(alpha: 0.22),
                                        s(4),
                                      ),
                                      SizedBox(height: s(3)),
                                      _bar(
                                        0.55,
                                        Colors.white.withValues(alpha: 0.12),
                                        s(4),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                // Bottom navigation hint.
                Container(
                  height: s(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.07),
                    borderRadius: BorderRadius.circular(s(6)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List<Widget>.generate(
                      4,
                      (int i) => Container(
                        width: s(6),
                        height: s(6),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i == 0
                              ? accent
                              : Colors.white.withValues(alpha: 0.24),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _bar(double widthFactor, Color color, double height) {
    return FractionallySizedBox(
      alignment: Alignment.centerLeft,
      widthFactor: widthFactor,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(999),
        ),
      ),
    );
  }
}
