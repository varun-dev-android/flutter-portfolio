import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../core/utils/launcher.dart';
import '../core/utils/responsive.dart';
import '../core/utils/section_navigator.dart';
import '../data/models.dart';
import '../data/screenshot_aspects.dart';
import '../widgets/animated/reveal_on_scroll.dart';

/// One project as a large showcase card.
///
/// A strip of the app's real screenshots glides sideways on one side (it
/// speeds up while the page scrolls and pauses under the pointer, and a tap
/// opens a full-screen viewer); the other side carries the name, a metric,
/// features, the stack as logos and store-style buttons. The card is tinted
/// with the project's own accent, decorated with slowly turning SVG rings,
/// and tilts toward the pointer on desktop.
class ProjectShowcase extends StatelessWidget {
  const ProjectShowcase({
    super.key,
    required this.project,
    required this.index,
    this.mirrored = false,
  });

  final Project project;
  final int index;

  /// Puts the screenshot strip on the right instead of the left.
  final bool mirrored;

  @override
  Widget build(BuildContext context) {
    final bool compact = Responsive.isCompact(context);
    final double stripHeight = Responsive.value<double>(
      context,
      mobile: 300,
      tablet: 360,
      desktop: 430,
    );

    final Widget strip = _ScreenshotStrip(
      project: project,
      height: stripHeight,
      reverse: mirrored,
    );
    final Widget details = _Details(project: project, index: index);

    return RevealOnScroll(
      offsetY: 40,
      offsetX: index.isEven ? -60 : 60,
      scaleFrom: 0.96,
      duration: const Duration(milliseconds: 760),
      child: Padding(
        padding: EdgeInsets.only(bottom: compact ? 28 : 40),
        child: _TiltCard(
          accent: project.accent,
          child: compact
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.only(top: 22),
                      child: strip,
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(22, 22, 22, 26),
                      child: details,
                    ),
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    if (!mirrored) ...<Widget>[
                      Expanded(flex: 7, child: strip),
                      Expanded(
                        flex: 5,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(8, 40, 40, 40),
                          child: details,
                        ),
                      ),
                    ] else ...<Widget>[
                      Expanded(
                        flex: 5,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(40, 40, 8, 40),
                          child: details,
                        ),
                      ),
                      Expanded(flex: 7, child: strip),
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}

// ===========================================================================
// Card shell: tint, decoration, hover lift and pointer tilt
// ===========================================================================

class _TiltCard extends StatefulWidget {
  const _TiltCard({required this.accent, required this.child});

  final Color accent;
  final Widget child;

  @override
  State<_TiltCard> createState() => _TiltCardState();
}

class _TiltCardState extends State<_TiltCard> {
  /// Pointer position across the card, -1..1 on each axis.
  Offset _pointer = Offset.zero;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final Color accent = widget.accent;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() {
        _hovered = false;
        _pointer = Offset.zero;
      }),
      onHover: (PointerHoverEvent e) {
        final RenderBox? box = context.findRenderObject() as RenderBox?;
        if (box == null || !box.hasSize) return;
        final Offset p = e.localPosition;
        setState(() {
          _pointer = Offset(
            (p.dx / box.size.width) * 2 - 1,
            (p.dy / box.size.height) * 2 - 1,
          );
        });
      },
      child: TweenAnimationBuilder<Offset>(
        tween: Tween<Offset>(end: _pointer),
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        builder: (BuildContext context, Offset tilt, Widget? child) {
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.0006)
              ..rotateX(-tilt.dy * 0.035)
              ..rotateY(tilt.dx * 0.035),
            child: child,
          );
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          transform: Matrix4.translationValues(0, _hovered ? -6 : 0, 0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[
                Color.alphaBlend(
                  accent.withValues(alpha: isDark ? 0.20 : 0.13),
                  theme.colorScheme.surface,
                ),
                Color.alphaBlend(
                  accent.withValues(alpha: isDark ? 0.06 : 0.035),
                  theme.colorScheme.surface,
                ),
              ],
            ),
            border: Border.all(color: accent.withValues(alpha: 0.22)),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: accent.withValues(alpha: _hovered ? 0.26 : 0.12),
                blurRadius: _hovered ? 46 : 28,
                offset: Offset(0, _hovered ? 22 : 14),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(29),
            child: Stack(
              children: <Widget>[
                // Slowly turning rings in the top corner, dot grid bottom.
                Positioned(
                  right: -70,
                  top: -70,
                  width: 260,
                  height: 260,
                  child: _TurningDecor(
                    asset: 'assets/decor/rings.svg',
                    color: accent.withValues(alpha: 0.22),
                  ),
                ),
                Positioned(
                  left: -24,
                  bottom: -24,
                  width: 130,
                  height: 130,
                  child: IgnorePointer(
                    child: SvgPicture.asset(
                      'assets/decor/dots.svg',
                      colorFilter: ColorFilter.mode(
                        accent.withValues(alpha: 0.16),
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                ),
                widget.child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TurningDecor extends StatefulWidget {
  const _TurningDecor({required this.asset, required this.color});

  final String asset;
  final Color color;

  @override
  State<_TurningDecor> createState() => _TurningDecorState();
}

class _TurningDecorState extends State<_TurningDecor>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 40),
  )..repeat();

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: RotationTransition(
          turns: _spin,
          child: SvgPicture.asset(
            widget.asset,
            colorFilter: ColorFilter.mode(widget.color, BlendMode.srcIn),
          ),
        ),
      ),
    );
  }
}

// ===========================================================================
// Screenshot strip
// ===========================================================================

class _ScreenshotStrip extends StatefulWidget {
  const _ScreenshotStrip({
    required this.project,
    required this.height,
    this.reverse = false,
  });

  final Project project;
  final double height;
  final bool reverse;

  @override
  State<_ScreenshotStrip> createState() => _ScreenshotStripState();
}

class _ScreenshotStripState extends State<_ScreenshotStrip>
    with SingleTickerProviderStateMixin {
  static const double _cruise = 26; // px/s at rest
  static const double _gap = 16;

  final ScrollController _controller = ScrollController();
  late final Ticker _ticker;
  Duration _last = Duration.zero;
  bool _paused = false;

  ScrollController? _page;
  double _lastPage = 0;
  double _boost = 0;

  List<String> get _shots => widget.project.screenshots;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick)..start();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _page = context
        .getInheritedWidgetOfExactType<SectionScope>()
        ?.notifier
        ?.scrollController;
  }

  void _tick(Duration elapsed) {
    final double dt = (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    if (dt <= 0 || dt > 0.25 || !_controller.hasClients) return;

    final ScrollController? page = _page;
    if (page != null && page.hasClients) {
      final double pixels = page.position.pixels;
      final double velocity = (pixels - _lastPage).abs() / dt;
      _lastPage = pixels;
      final double target = (velocity * 0.35).clamp(0.0, 420.0);
      _boost = target > _boost
          ? _boost + (target - _boost) * math.min(1, dt * 10)
          : _boost * math.exp(-dt * 2.4);
    }

    final double speed = _paused ? _boost * 0.3 : _cruise + _boost;
    if (speed > 0.5) {
      _controller.jumpTo(_controller.offset + speed * dt);
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _controller.dispose();
    super.dispose();
  }

  double _widthOf(String asset) =>
      widget.height * (screenshotAspect[asset] ?? 0.5625);

  @override
  Widget build(BuildContext context) {
    if (_shots.isEmpty) return SizedBox(height: widget.height);

    return MouseRegion(
      onEnter: (_) => _paused = true,
      onExit: (_) => _paused = false,
      child: SizedBox(
        height: widget.height,
        child: ShaderMask(
          // Fade the ends so shots glide in and out of the card.
          shaderCallback: (Rect bounds) => const LinearGradient(
            colors: <Color>[
              Color(0x00000000),
              Color(0xFF000000),
              Color(0xFF000000),
              Color(0x00000000),
            ],
            stops: <double>[0, 0.07, 0.93, 1],
          ).createShader(bounds),
          blendMode: BlendMode.dstIn,
          child: NotificationListener<ScrollNotification>(
            onNotification: (_) => true,
            child: ListView.builder(
              controller: _controller,
              scrollDirection: Axis.horizontal,
              reverse: widget.reverse,
              physics: const NeverScrollableScrollPhysics(),
              itemBuilder: (BuildContext context, int i) {
                final int at = i % _shots.length;
                final String asset = _shots[at];
                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: _gap / 2,
                    vertical: 14,
                  ),
                  child: _Shot(
                    asset: asset,
                    width:
                        _widthOf(asset) *
                        ((widget.height - 28) / widget.height),
                    accent: widget.project.accent,
                    onTap: () => _openViewer(context, widget.project, at),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _Shot extends StatefulWidget {
  const _Shot({
    required this.asset,
    required this.width,
    required this.accent,
    required this.onTap,
  });

  final String asset;
  final double width;
  final Color accent;
  final VoidCallback onTap;

  @override
  State<_Shot> createState() => _ShotState();
}

class _ShotState extends State<_Shot> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.zoomIn,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedScale(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          scale: _hovered ? 1.04 : 1,
          child: Container(
            width: widget.width,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              color: widget.accent.withValues(alpha: 0.12),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: Colors.black.withValues(alpha: _hovered ? 0.28 : 0.16),
                  blurRadius: _hovered ? 26 : 16,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Image.asset(
                widget.asset,
                fit: BoxFit.cover,
                cacheWidth: 520,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Full-screen screenshot viewer opened from the strip.
void _openViewer(BuildContext context, Project project, int start) {
  showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Close',
    barrierColor: const Color(0xE61C1012),
    transitionDuration: const Duration(milliseconds: 320),
    pageBuilder: (BuildContext context, _, _) =>
        _Viewer(project: project, start: start),
    transitionBuilder:
        (BuildContext context, Animation<double> a, _, Widget child) {
          final Animation<double> curved = CurvedAnimation(
            parent: a,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.94, end: 1).animate(curved),
              child: child,
            ),
          );
        },
  );
}

class _Viewer extends StatefulWidget {
  const _Viewer({required this.project, required this.start});

  final Project project;
  final int start;

  @override
  State<_Viewer> createState() => _ViewerState();
}

class _ViewerState extends State<_Viewer> {
  late final PageController _pages = PageController(initialPage: widget.start);
  late int _index = widget.start;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _go(int delta) {
    final int n = widget.project.screenshots.length;
    _pages.animateToPage(
      (_index + delta).clamp(0, n - 1),
      duration: const Duration(milliseconds: 360),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<String> shots = widget.project.screenshots;
    final bool wide = MediaQuery.sizeOf(context).width > 700;

    return SafeArea(
      child: Material(
        type: MaterialType.transparency,
        child: Stack(
          children: <Widget>[
            PageView.builder(
              controller: _pages,
              itemCount: shots.length,
              onPageChanged: (int i) => setState(() => _index = i),
              itemBuilder: (BuildContext context, int i) => Padding(
                padding: EdgeInsets.fromLTRB(
                  wide ? 90 : 16,
                  64,
                  wide ? 90 : 16,
                  56,
                ),
                child: Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.asset(shots[i], fit: BoxFit.contain),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 12,
              left: 20,
              right: 12,
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      '${widget.project.name}  ·  ${_index + 1} / ${shots.length}',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.close_rounded, color: Colors.white),
                  ),
                ],
              ),
            ),
            if (wide && shots.length > 1) ...<Widget>[
              Positioned(
                left: 20,
                top: 0,
                bottom: 0,
                child: Center(
                  child: _ArrowButton(
                    icon: Icons.chevron_left_rounded,
                    onTap: () => _go(-1),
                  ),
                ),
              ),
              Positioned(
                right: 20,
                top: 0,
                bottom: 0,
                child: Center(
                  child: _ArrowButton(
                    icon: Icons.chevron_right_rounded,
                    onTap: () => _go(1),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ArrowButton extends StatelessWidget {
  const _ArrowButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.12),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Icon(icon, color: Colors.white, size: 28),
        ),
      ),
    );
  }
}

// ===========================================================================
// Details column
// ===========================================================================

/// Brand logo for a technology name, when one is bundled.
String? _techLogo(String tech) {
  final String t = tech.toLowerCase();
  if (t == 'flutter') return 'assets/logos/flutter.svg';
  if (t == 'dart') return 'assets/logos/dart.svg';
  if (t.contains('firebase') || t == 'fcm') return 'assets/logos/firebase.svg';
  if (t.contains('google maps')) return 'assets/logos/googlemaps.svg';
  if (t.contains('shopify')) return 'assets/logos/shopify.svg';
  if (t.contains('woocommerce')) return 'assets/logos/woocommerce.svg';
  if (t.contains('wordpress')) return 'assets/logos/wordpress.svg';
  if (t.contains('bigcommerce')) return 'assets/logos/bigcommerce.svg';
  if (t.contains('graphql')) return 'assets/logos/graphql.svg';
  return null;
}

IconData _techIcon(String tech) {
  final String t = tech.toLowerCase();
  if (t.contains('payment')) return Icons.payments_outlined;
  if (t.contains('webrtc')) return Icons.videocam_outlined;
  if (t.contains('location')) return Icons.my_location_rounded;
  if (t.contains('astro')) return Icons.auto_awesome_outlined;
  return Icons.api_rounded;
}

class _Details extends StatelessWidget {
  const _Details({required this.project, required this.index});

  final Project project;
  final int index;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool compact = Responsive.isCompact(context);
    final Color accent = project.accent;
    final String number = index < 9 ? '0${index + 1}' : '${index + 1}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            // App icon tile in the project's colours.
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: <Color>[
                    accent,
                    Color.lerp(accent, Colors.white, 0.35)!,
                  ],
                ),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: accent.withValues(alpha: 0.35),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Icon(project.icon, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 14),
            // Outlined ordinal.
            Text(
              number,
              style: TextStyle(
                fontFamily: 'Sora',
                fontWeight: FontWeight.w700,
                fontSize: compact ? 34 : 42,
                height: 1,
                foreground: Paint()
                  ..style = PaintingStyle.stroke
                  ..strokeWidth = 1.4
                  ..color = accent.withValues(alpha: 0.55),
              ),
            ),
            const Spacer(),
            if (project.metric != null && !compact)
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.13),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: accent.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(Icons.trending_up_rounded, size: 13, color: accent),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          project.metric!,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: accent,
                            fontSize: 11.5,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 20),
        Text(
          project.name,
          style: theme.textTheme.displaySmall?.copyWith(
            fontSize: compact ? 28 : 36,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          project.tagline,
          style: TextStyle(
            fontFamily: 'InstrumentSerif',
            fontStyle: FontStyle.italic,
            fontSize: compact ? 19 : 22,
            height: 1.25,
            color: accent,
          ),
        ),
        if (project.metric != null && compact) ...<Widget>[
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              Icon(Icons.trending_up_rounded, size: 15, color: accent),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  project.metric!,
                  style: theme.textTheme.labelLarge?.copyWith(color: accent),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 14),
        Text(project.description, style: theme.textTheme.bodyMedium),
        const SizedBox(height: 18),
        for (final String feature in project.features.take(4))
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  margin: const EdgeInsets.only(top: 3),
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: accent.withValues(alpha: 0.16),
                  ),
                  child: Icon(Icons.check_rounded, size: 11, color: accent),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    feature,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontSize: 13.5,
                      color: theme.colorScheme.onSurface.withValues(
                        alpha: 0.82,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 7,
          runSpacing: 7,
          children: <Widget>[
            for (final String tech in project.technologies)
              _TechPill(label: tech, accent: accent),
          ],
        ),
        if (project.links.isNotEmpty) ...<Widget>[
          const SizedBox(height: 22),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: <Widget>[
              for (final ProjectLink link in project.links)
                _StoreBadge(link: link),
            ],
          ),
        ],
      ],
    );
  }
}

class _TechPill extends StatelessWidget {
  const _TechPill({required this.label, required this.accent});

  final String label;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final String? logo = _techLogo(label);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: theme.colorScheme.outline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (logo != null)
            SvgPicture.asset(
              logo,
              width: 12,
              height: 12,
              colorFilter: ColorFilter.mode(accent, BlendMode.srcIn),
            )
          else
            Icon(_techIcon(label), size: 12, color: accent),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.8),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Black store-style button: a logo, a small caption and the store's name.
class _StoreBadge extends StatefulWidget {
  const _StoreBadge({required this.link});

  final ProjectLink link;

  @override
  State<_StoreBadge> createState() => _StoreBadgeState();
}

class _StoreBadgeState extends State<_StoreBadge> {
  bool _hovered = false;

  ({String? logo, String caption, String title}) get _look {
    final String label = widget.link.label;
    final String l = label.toLowerCase();
    if (l.contains('play')) {
      return (
        logo: 'assets/logos/googleplay.svg',
        caption: 'GET IT ON',
        title: 'Google Play',
      );
    }
    if (l.contains('shopify')) {
      return (
        logo: 'assets/logos/shopify.svg',
        caption: 'FIND IT ON',
        title: 'Shopify App Store',
      );
    }
    if (l.contains('wordpress')) {
      return (
        logo: 'assets/logos/wordpress.svg',
        caption: 'GET THE',
        title: 'WordPress Plugin',
      );
    }
    return (logo: null, caption: 'VISIT', title: label);
  }

  @override
  Widget build(BuildContext context) {
    final ({String? logo, String caption, String title}) look = _look;
    final bool enabled = widget.link.url.isNotEmpty;

    return MouseRegion(
      cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: enabled ? () => Launcher.open(context, widget.link.url) : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          transform: Matrix4.translationValues(0, _hovered ? -3 : 0, 0),
          padding: const EdgeInsets.fromLTRB(12, 8, 16, 8),
          decoration: BoxDecoration(
            color: const Color(0xFF141012),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFF5A4A4D)),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Colors.black.withValues(alpha: _hovered ? 0.30 : 0.14),
                blurRadius: _hovered ? 20 : 10,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (look.logo != null)
                SvgPicture.asset(
                  look.logo!,
                  width: 22,
                  height: 22,
                  colorFilter: const ColorFilter.mode(
                    Colors.white,
                    BlendMode.srcIn,
                  ),
                )
              else
                Icon(widget.link.icon, size: 22, color: Colors.white),
              const SizedBox(width: 10),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      look.caption,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 9,
                        height: 1.1,
                        letterSpacing: 0.8,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFD9CFD1),
                      ),
                    ),
                    Text(
                      look.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 15,
                        height: 1.2,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
