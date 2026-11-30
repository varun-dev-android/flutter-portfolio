import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../core/constants/app_colors.dart';
import '../core/services/resume_service.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/responsive.dart';
import '../core/utils/section_navigator.dart';
import '../data/models.dart';
import '../data/portfolio_data.dart';
import '../navigation/top_nav_bar.dart';
import '../widgets/animated/animated_counter.dart';
import '../widgets/animated/reveal_on_scroll.dart';
import '../widgets/animated/viewport_trigger.dart';
import '../widgets/section_shell.dart';
import 'how_i_work_section.dart' show FloatingIllustration;

/// The recruiter-facing argument, on an espresso band: six reasons laid out
/// as a bento, each with its own visual (live counters, illustrations, a
/// speed gauge, the stack as a chain), under a ribbon of outlined keywords.
/// A soft spotlight follows the pointer across each card.
class WhyHireMeSection extends StatelessWidget {
  const WhyHireMeSection({super.key});

  @override
  Widget build(BuildContext context) {
    final DeviceKind kind = Responsive.of(context);
    final Map<ValueVisual, ValueProp> props = <ValueVisual, ValueProp>{
      for (final ValueProp p in PortfolioData.valueProps) p.visual: p,
    };

    Widget card(ValueVisual v, {int delay = 0}) => RevealOnScroll(
      delay: Duration(milliseconds: delay),
      scaleFrom: 0.92,
      offsetY: 30,
      child: _SpotlightCard(prop: props[v]!),
    );

    const double gap = 18;
    final Widget grid;
    if (kind == DeviceKind.desktop || kind == DeviceKind.wide) {
      grid = Column(
        children: <Widget>[
          _row(
            <Widget>[
              card(ValueVisual.shipped),
              card(ValueVisual.clients, delay: 90),
            ],
            flexes: <int>[2, 1],
          ),
          const SizedBox(height: gap),
          _row(<Widget>[
            card(ValueVisual.ai),
            card(ValueVisual.payments, delay: 90),
            card(ValueVisual.performance, delay: 180),
          ]),
          const SizedBox(height: gap),
          _row(
            <Widget>[
              card(ValueVisual.ownership),
              const RevealOnScroll(
                delay: Duration(milliseconds: 90),
                scaleFrom: 0.92,
                child: _TalkCard(),
              ),
            ],
            flexes: <int>[2, 1],
          ),
        ],
      );
    } else if (kind == DeviceKind.tablet) {
      grid = Column(
        children: <Widget>[
          card(ValueVisual.shipped),
          const SizedBox(height: gap),
          _row(<Widget>[
            card(ValueVisual.clients),
            card(ValueVisual.ai, delay: 90),
          ]),
          const SizedBox(height: gap),
          _row(<Widget>[
            card(ValueVisual.payments),
            card(ValueVisual.performance, delay: 90),
          ]),
          const SizedBox(height: gap),
          card(ValueVisual.ownership),
          const SizedBox(height: gap),
          const _TalkCard(),
        ],
      );
    } else {
      grid = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (final ValueVisual v in ValueVisual.values) ...<Widget>[
            card(v),
            const SizedBox(height: gap),
          ],
          const RevealOnScroll(scaleFrom: 0.92, child: _TalkCard()),
        ],
      );
    }

    // An espresso band in the middle of the light page: the dark theme
    // supplies matching text colours for everything inside it.
    return Theme(
      data: AppTheme.dark(),
      child: SectionShell(
        id: 'why-hire-me',
        background: AppColors.espresso,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const _OutlineRibbon(),
            const SizedBox(height: 36),
            const SectionHeader(
              eyebrow: 'Why hire me',
              title: 'Hire the developer who has already shipped',
              accent: 'already shipped',
              alignment: CrossAxisAlignment.center,
              subtitle:
                  'Six reasons backed by shipped apps, live users and '
                  'measured results — not adjectives.',
            ),
            const SizedBox(height: 44),
            grid,
          ],
        ),
      ),
    );
  }

  /// Equal-height row of cards.
  static Widget _row(List<Widget> children, {List<int>? flexes}) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (int i = 0; i < children.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(width: 18),
            Expanded(flex: flexes?[i] ?? 1, child: children[i]),
          ],
        ],
      ),
    );
  }
}

// ===========================================================================
// Ribbon of outlined keywords
// ===========================================================================

class _OutlineRibbon extends StatefulWidget {
  const _OutlineRibbon();

  @override
  State<_OutlineRibbon> createState() => _OutlineRibbonState();
}

class _OutlineRibbonState extends State<_OutlineRibbon>
    with SingleTickerProviderStateMixin {
  static const List<String> _words = <String>[
    'SHIPPED',
    'CLIENT-FIRST',
    'AI-POWERED',
    '60 FPS',
    'PAYMENTS',
    'PLAY STORE',
    'NODE.JS',
  ];

  final ScrollController _controller = ScrollController();
  late final Ticker _ticker;
  Duration _last = Duration.zero;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((Duration elapsed) {
      final double dt = (elapsed - _last).inMicroseconds / 1e6;
      _last = elapsed;
      if (dt > 0 && dt < 0.25 && _controller.hasClients) {
        _controller.jumpTo(_controller.offset + 30 * dt);
      }
    })..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double size = Responsive.value<double>(
      context,
      mobile: 34,
      tablet: 46,
      desktop: 56,
    );

    return SizedBox(
      height: size * 1.3,
      child: ShaderMask(
        shaderCallback: (Rect bounds) => const LinearGradient(
          colors: <Color>[
            Color(0x00000000),
            Color(0xFF000000),
            Color(0xFF000000),
            Color(0x00000000),
          ],
          stops: <double>[0, 0.1, 0.9, 1],
        ).createShader(bounds),
        blendMode: BlendMode.dstIn,
        child: NotificationListener<ScrollNotification>(
          onNotification: (_) => true,
          child: ListView.builder(
            controller: _controller,
            scrollDirection: Axis.horizontal,
            physics: const NeverScrollableScrollPhysics(),
            itemBuilder: (BuildContext context, int i) {
              final bool solid = i % 3 == 1;
              return Padding(
                padding: EdgeInsets.symmetric(horizontal: size * 0.32),
                child: Row(
                  children: <Widget>[
                    Text(
                      _words[i % _words.length],
                      style: TextStyle(
                        fontFamily: 'Sora',
                        fontWeight: FontWeight.w700,
                        fontSize: size,
                        height: 1.2,
                        letterSpacing: -1,
                        color: solid
                            ? AppColors.brandLight.withValues(alpha: 0.9)
                            : null,
                        foreground: solid
                            ? null
                            : (Paint()
                                ..style = PaintingStyle.stroke
                                ..strokeWidth = 1.2
                                ..color = Colors.white.withValues(alpha: 0.32)),
                      ),
                    ),
                    SizedBox(width: size * 0.64),
                    Icon(
                      Icons.auto_awesome,
                      size: size * 0.42,
                      color: AppColors.brandAccent.withValues(alpha: 0.8),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

// ===========================================================================
// Card shell with pointer spotlight
// ===========================================================================

class _Spotlight extends StatefulWidget {
  const _Spotlight({required this.child});

  final Widget child;

  @override
  State<_Spotlight> createState() => _SpotlightState();
}

class _SpotlightState extends State<_Spotlight> {
  /// Where the glow is centred, or null when the pointer is outside.
  Alignment? _at;

  void _track(PointerHoverEvent e) {
    final Size? size = context.size;
    if (size == null || size.isEmpty) return;
    setState(() {
      _at = Alignment(
        e.localPosition.dx / size.width * 2 - 1,
        e.localPosition.dy / size.height * 2 - 1,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool on = _at != null;

    // No LayoutBuilder here: the bento's equal-height rows measure cards
    // with intrinsic sizing, which LayoutBuilder cannot answer.
    return MouseRegion(
      onHover: _track,
      onExit: (_) => setState(() => _at = null),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        transform: Matrix4.translationValues(0, on ? -4 : 0, 0),
        decoration: BoxDecoration(
          color: const Color(0xFF341F21),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: on
                ? AppColors.brandLight.withValues(alpha: 0.55)
                : Colors.white.withValues(alpha: 0.08),
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: AppColors.brand.withValues(alpha: on ? 0.28 : 0),
              blurRadius: 34,
              offset: const Offset(0, 16),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(23),
          child: Stack(
            // Pass the row's stretched height on, so tiles fill their cell.
            fit: StackFit.passthrough,
            children: <Widget>[
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 220),
                    opacity: on ? 1 : 0,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          center: _at ?? Alignment.topCenter,
                          radius: 0.9,
                          colors: <Color>[
                            AppColors.brandLight.withValues(alpha: 0.20),
                            AppColors.brand.withValues(alpha: 0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              widget.child,
            ],
          ),
        ),
      ),
    );
  }
}

class _SpotlightCard extends StatelessWidget {
  const _SpotlightCard({required this.prop});

  final ValueProp prop;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return _Spotlight(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SizedBox(
            // On phones the shipped card shows counters only, which need
            // less room than the illustrations.
            height: prop.visual == ValueVisual.shipped &&
                    Responsive.isMobile(context)
                ? 112
                : 170,
            child: _visualFor(prop.visual),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 6, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        gradient: AppColors.primaryGradient,
                      ),
                      child: Icon(prop.icon, size: 17, color: Colors.white),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        prop.title,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontSize: 17.5,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(prop.description, style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _visualFor(ValueVisual v) {
    switch (v) {
      case ValueVisual.shipped:
        return const _ShippedVisual();
      case ValueVisual.clients:
        return const _Illustration('assets/illustrations/client-meeting.svg');
      case ValueVisual.ai:
        return const _Illustration('assets/illustrations/ai-workflow.svg');
      case ValueVisual.payments:
        return const _Illustration('assets/illustrations/svc-payments.svg');
      case ValueVisual.performance:
        return const _GaugeVisual();
      case ValueVisual.ownership:
        return const _StackVisual();
    }
  }
}

/// An SVG scene on a warm cream plate, so the light illustrations sit
/// comfortably on the dark card.
class _Illustration extends StatelessWidget {
  const _Illustration(this.asset);

  final String asset;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xFFFFF4F1),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: FloatingIllustration(asset: asset, amplitude: 3),
        ),
      ),
    );
  }
}

// ===========================================================================
// Visuals
// ===========================================================================

/// Live counters over a fan of real app screenshots.
class _ShippedVisual extends StatelessWidget {
  const _ShippedVisual();

  static const List<String> _shots = <String>[
    'assets/images/disposable-2.jpg',
    'assets/images/astroone-5.jpg',
    'assets/images/astro-saath-2.jpg',
    'assets/images/astrolove-1.jpg',
    'assets/images/disposable-driver-1.jpg',
    'assets/images/chokidaar-1.jpg',
  ];

  @override
  Widget build(BuildContext context) {
    final bool narrow = Responsive.isMobile(context);
    final TextStyle number = TextStyle(
      fontFamily: 'Sora',
      fontWeight: FontWeight.w700,
      fontSize: narrow ? 26 : 34,
      height: 1,
      color: Colors.white,
    );

    Widget stat(int value, String suffix, String label) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (Rect b) =>
              AppColors.headlineGradient.createShader(b),
          child: AnimatedCounter(value: value, suffix: suffix, style: number),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 11.5,
            color: Colors.white.withValues(alpha: 0.6),
          ),
        ),
      ],
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 22, 16, 6),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Wrap(
              spacing: narrow ? 18 : 28,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.end,
              children: <Widget>[
                stat(PortfolioData.playStoreAppCount, '', 'Play Store apps'),
                stat(100, 'K+', 'Downloads'),
                stat(20, '+', 'Projects'),
              ],
            ),
          ),
          if (!narrow)
            SizedBox(
              width: 210,
              child: Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  for (int i = 0; i < _shots.length; i++)
                    Positioned(
                      left: i * 30.0,
                      top: 14 + (i.isEven ? 0 : 10),
                      child: Transform.rotate(
                        angle: (i - 2.5) * 0.06,
                        child: Container(
                          width: 62,
                          height: 112,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: const Color(0xFF341F21),
                              width: 2,
                            ),
                            boxShadow: <BoxShadow>[
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.35),
                                blurRadius: 12,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.asset(
                              _shots[i],
                              fit: BoxFit.cover,
                              alignment: Alignment.topCenter,
                              cacheWidth: 160,
                              errorBuilder: (_, _, _) =>
                                  const ColoredBox(color: Color(0xFF4A2F31)),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// A speed gauge that sweeps up to "60 fps" when it scrolls into view.
class _GaugeVisual extends StatefulWidget {
  const _GaugeVisual();

  @override
  State<_GaugeVisual> createState() => _GaugeVisualState();
}

class _GaugeVisualState extends State<_GaugeVisual>
    with SingleTickerProviderStateMixin, ViewportTriggerMixin<_GaugeVisual> {
  late final AnimationController _sweep = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  @override
  void onEnterViewport() => _sweep.forward();

  @override
  void dispose() {
    _sweep.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 6),
      child: AnimatedBuilder(
        animation: _sweep,
        builder: (BuildContext context, _) {
          final double t = Curves.easeOutCubic.transform(_sweep.value);
          return Row(
            children: <Widget>[
              SizedBox(
                width: 130,
                height: 130,
                child: CustomPaint(
                  painter: _GaugePainter(t),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          '${(60 * t).round()}',
                          style: const TextStyle(
                            fontFamily: 'Sora',
                            fontWeight: FontWeight.w700,
                            fontSize: 32,
                            height: 1,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'FPS',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 11,
                            letterSpacing: 1.4,
                            fontWeight: FontWeight.w700,
                            color: Colors.white.withValues(alpha: 0.6),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      '−${(40 * t).round()}%',
                      style: const TextStyle(
                        fontFamily: 'Sora',
                        fontWeight: FontWeight.w700,
                        fontSize: 26,
                        color: AppColors.accentMint,
                      ),
                    ),
                    Text(
                      'load time on a live product suite',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        height: 1.4,
                        color: Colors.white.withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  const _GaugePainter(this.t);

  final double t;

  static const double _start = math.pi * 0.75;
  static const double _sweepMax = math.pi * 1.5;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    final Rect arc = rect.deflate(8);

    final Paint track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round
      ..color = Colors.white.withValues(alpha: 0.08);
    canvas.drawArc(arc, _start, _sweepMax, false, track);

    final Paint fill = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round
      ..shader = const SweepGradient(
        startAngle: _start,
        endAngle: _start + _sweepMax,
        colors: <Color>[
          AppColors.brand,
          AppColors.brandAccent,
          AppColors.accentMint,
        ],
        tileMode: TileMode.clamp,
      ).createShader(arc);
    canvas.drawArc(arc, _start, _sweepMax * 0.92 * t, false, fill);
  }

  @override
  bool shouldRepaint(_GaugePainter old) => old.t != t;
}

/// The full stack a feature touches, as a chain of logo pills.
class _StackVisual extends StatelessWidget {
  const _StackVisual();

  static const List<(String, String?, IconData)> _layers =
      <(String, String?, IconData)>[
        ('Flutter UI', 'assets/logos/flutter.svg', Icons.phone_iphone),
        ('State', 'assets/logos/getx.svg', Icons.account_tree_outlined),
        ('APIs', 'assets/logos/graphql.svg', Icons.api_rounded),
        ('Firebase', 'assets/logos/firebase.svg', Icons.cloud_outlined),
        ('Node.js', 'assets/logos/nodedotjs.svg', Icons.dns_outlined),
        ('Play Store', 'assets/logos/googleplay.svg', Icons.shop_outlined),
      ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 8),
      child: Center(
        child: Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 6,
          runSpacing: 10,
          children: <Widget>[
            for (int i = 0; i < _layers.length; i++) ...<Widget>[
              if (i > 0)
                Icon(
                  Icons.arrow_forward_rounded,
                  size: 15,
                  color: Colors.white.withValues(alpha: 0.35),
                ),
              RevealOnScroll(
                delay: Duration(milliseconds: 120 * i),
                offsetY: 0,
                offsetX: -16,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.12),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      if (_layers[i].$2 != null)
                        SvgPicture.asset(
                          _layers[i].$2!,
                          width: 15,
                          height: 15,
                          colorFilter: const ColorFilter.mode(
                            AppColors.brandLight,
                            BlendMode.srcIn,
                          ),
                        )
                      else
                        Icon(
                          _layers[i].$3,
                          size: 15,
                          color: AppColors.brandLight,
                        ),
                      const SizedBox(width: 7),
                      Text(
                        _layers[i].$1,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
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

/// Closing tile: the two actions a recruiter wants at this point.
class _TalkCard extends StatelessWidget {
  const _TalkCard();

  @override
  Widget build(BuildContext context) {
    return _Spotlight(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              AppColors.brand.withValues(alpha: 0.85),
              AppColors.brandAccent.withValues(alpha: 0.85),
            ],
          ),
        ),
        padding: const EdgeInsets.all(26),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text.rich(
              const TextSpan(
                children: <InlineSpan>[
                  TextSpan(text: "Let's "),
                  TextSpan(
                    text: 'talk',
                    style: TextStyle(
                      fontFamily: 'InstrumentSerif',
                      fontStyle: FontStyle.italic,
                      fontWeight: FontWeight.w400,
                      fontSize: 40,
                    ),
                  ),
                ],
              ),
              style: const TextStyle(
                fontFamily: 'Sora',
                fontWeight: FontWeight.w700,
                fontSize: 34,
                height: 1.1,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Open to Flutter roles and freelance work. I reply within a day.',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 14,
                height: 1.5,
                color: Colors.white.withValues(alpha: 0.9),
              ),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: <Widget>[
                _PillButton(
                  label: 'Hire me',
                  icon: Icons.handshake_outlined,
                  filled: true,
                  onTap: () => SectionScope.read(
                    context,
                  ).scrollTo('contact', navBarHeight: kNavBarHeight),
                ),
                _PillButton(
                  label: 'CV',
                  icon: Icons.file_download_outlined,
                  onTap: ResumeService.download,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PillButton extends StatelessWidget {
  const _PillButton({
    required this.label,
    required this.icon,
    required this.onTap,
    this.filled = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final Color ink = filled ? AppColors.brand : Colors.white;
    return Material(
      color: filled ? Colors.white : Colors.white.withValues(alpha: 0.12),
      shape: StadiumBorder(
        side: BorderSide(
          color: Colors.white.withValues(alpha: filled ? 1 : 0.6),
        ),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(icon, size: 17, color: ink),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
