import 'dart:async';

import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/services/resume_service.dart';
import '../core/utils/responsive.dart';
import '../core/utils/section_navigator.dart';
import '../data/models.dart';
import '../data/portfolio_data.dart';
import '../navigation/top_nav_bar.dart';
import '../widgets/animated/animated_counter.dart';
import '../widgets/animated/reveal_on_scroll.dart';
import '../widgets/background/aurora_background.dart';
import '../widgets/buttons.dart';
import '../widgets/glass_card.dart';
import '../widgets/tag_chip.dart';

/// Above-the-fold introduction: name, positioning line, calls to action and a
/// Flutter-themed code visual.
class HeroSection extends StatelessWidget {
  const HeroSection({super.key});

  @override
  Widget build(BuildContext context) {
    final bool compact = Responsive.isCompact(context);
    final double gutter = Responsive.gutter(context);
    final double minHeight =
        (MediaQuery.sizeOf(context).height - kNavBarHeight).clamp(560.0, 980.0);

    return Container(
      key: SectionScope.read(context).keyFor('home'),
      width: double.infinity,
      constraints: BoxConstraints(minHeight: minHeight),
      child: DotGridBackground(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            gutter,
            kNavBarHeight + (compact ? 48 : 64),
            gutter,
            compact ? 64 : 80,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints:
                  const BoxConstraints(maxWidth: Responsive.maxContentWidth),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (compact)
                    Column(
                      children: <Widget>[
                        const _HeroCopy(centered: true),
                        const SizedBox(height: 44),
                        const _HeroVisual(),
                      ],
                    )
                  else
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: const <Widget>[
                        Expanded(flex: 6, child: _HeroCopy()),
                        SizedBox(width: 48),
                        Expanded(flex: 5, child: _HeroVisual()),
                      ],
                    ),
                  SizedBox(height: compact ? 56 : 72),
                  const _StatsStrip(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroCopy extends StatelessWidget {
  const _HeroCopy({this.centered = false});

  final bool centered;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final CrossAxisAlignment align =
        centered ? CrossAxisAlignment.center : CrossAxisAlignment.start;
    final TextAlign textAlign = centered ? TextAlign.center : TextAlign.start;

    final double nameSize = Responsive.value<double>(
      context,
      mobile: 38,
      tablet: 50,
      desktop: 58,
      wide: 64,
    );

    return Column(
      crossAxisAlignment: align,
      children: <Widget>[
        const RevealOnScroll(child: _AvailabilityBadge()),
        const SizedBox(height: 24),
        RevealOnScroll(
          delay: const Duration(milliseconds: 80),
          child: Text(
            PortfolioData.heroGreeting,
            textAlign: textAlign,
            style: theme.textTheme.displayLarge?.copyWith(fontSize: nameSize),
          ),
        ),
        const SizedBox(height: 16),
        RevealOnScroll(
          delay: const Duration(milliseconds: 160),
          child: _GradientHeadline(textAlign: textAlign),
        ),
        const SizedBox(height: 22),
        RevealOnScroll(
          delay: const Duration(milliseconds: 240),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Text(
              PortfolioData.heroSummary,
              textAlign: textAlign,
              style: theme.textTheme.bodyLarge,
            ),
          ),
        ),
        const SizedBox(height: 34),
        RevealOnScroll(
          delay: const Duration(milliseconds: 320),
          child: Wrap(
            spacing: 14,
            runSpacing: 14,
            alignment: centered ? WrapAlignment.center : WrapAlignment.start,
            children: <Widget>[
              PrimaryButton(
                label: 'View My Projects',
                icon: Icons.grid_view_rounded,
                onPressed: () => SectionScope.read(context)
                    .scrollTo('projects', navBarHeight: kNavBarHeight),
              ),
              const _DownloadResumeButton(),
              GhostButton(
                label: 'Contact Me',
                icon: Icons.mail_outline_rounded,
                onPressed: () => SectionScope.read(context)
                    .scrollTo('contact', navBarHeight: kNavBarHeight),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Green pulse + "Open to work" pill.
class _AvailabilityBadge extends StatefulWidget {
  const _AvailabilityBadge();

  @override
  State<_AvailabilityBadge> createState() => _AvailabilityBadgeState();
}

class _AvailabilityBadgeState extends State<_AvailabilityBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color mint = AppColors.accentMintFor(theme.brightness);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: mint.withValues(alpha: 0.12),
        border: Border.all(color: mint.withValues(alpha: 0.38)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          FadeTransition(
            opacity: Tween<double>(begin: 0.35, end: 1).animate(_controller),
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(shape: BoxShape.circle, color: mint),
            ),
          ),
          const SizedBox(width: 9),
          Flexible(
            child: Text(
              '${PortfolioData.availabilityLabel} · '
              '${PortfolioData.preferredRoles}',
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium?.copyWith(
                color: mint,
                letterSpacing: 0.3,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The positioning line, with the role half painted in the brand gradient and
/// the role itself cycling through related titles.
class _GradientHeadline extends StatefulWidget {
  const _GradientHeadline({required this.textAlign});

  final TextAlign textAlign;

  @override
  State<_GradientHeadline> createState() => _GradientHeadlineState();
}

class _GradientHeadlineState extends State<_GradientHeadline> {
  int _index = 0;
  Timer? _rotation;

  @override
  void initState() {
    super.initState();
    // Advances the rotating title every 2.6s. A cancellable Timer (rather
    // than a chained delayed future) means nothing is left pending once the
    // widget unmounts.
    _rotation = Timer.periodic(
      const Duration(milliseconds: 2600),
      (_) {
        if (!mounted) return;
        setState(() {
          _index = (_index + 1) % PortfolioData.heroRotatingTitles.length;
        });
      },
    );
  }

  @override
  void dispose() {
    _rotation?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final double size = Responsive.value<double>(
      context,
      mobile: 19,
      tablet: 23,
      desktop: 26,
    );

    final TextStyle style = theme.textTheme.headlineMedium!.copyWith(
      fontSize: size,
      fontWeight: FontWeight.w600,
    );

    return Column(
      crossAxisAlignment: widget.textAlign == TextAlign.center
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: <Widget>[
        ShaderMask(
          shaderCallback: (Rect bounds) =>
              AppColors.headlineGradientFor(theme.brightness)
                  .createShader(bounds),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 420),
            transitionBuilder: (Widget child, Animation<double> animation) {
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.28),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              );
            },
            child: Text(
              PortfolioData.heroRotatingTitles[_index],
              key: ValueKey<int>(_index),
              textAlign: widget.textAlign,
              style: style.copyWith(color: Colors.white),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Building Scalable & Beautiful Mobile Applications',
          textAlign: widget.textAlign,
          style: style.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.9),
          ),
        ),
      ],
    );
  }
}

/// Résumé download button — reads the bundled PDF and hands it to the browser.
class _DownloadResumeButton extends StatefulWidget {
  const _DownloadResumeButton();

  @override
  State<_DownloadResumeButton> createState() => _DownloadResumeButtonState();
}

class _DownloadResumeButtonState extends State<_DownloadResumeButton> {
  bool _busy = false;

  Future<void> _download() async {
    setState(() => _busy = true);
    final bool ok = await ResumeService.download();
    if (!mounted) return;
    setState(() => _busy = false);

    if (!ok) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Resume download is unavailable right now.'),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return GhostButton(
      label: _busy ? 'Preparing…' : 'Download Resume',
      icon: Icons.file_download_outlined,
      onPressed: _busy ? null : _download,
    );
  }
}

/// Glass "editor window" showing a small, real Dart snippet plus floating
/// technology chips — a Flutter-native alternative to stock illustration.
class _HeroVisual extends StatelessWidget {
  const _HeroVisual();

  @override
  Widget build(BuildContext context) {
    return RevealOnScroll(
      delay: const Duration(milliseconds: 260),
      offsetY: 36,
      child: Column(
        children: <Widget>[
          const _CodeWindow(),
          const SizedBox(height: 22),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: <Widget>[
              for (final Skill skill in PortfolioData.heroSkillChips)
                TagChip(
                  label: skill.name,
                  icon: skill.icon,
                  color: skill.color,
                  filled: true,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CodeWindow extends StatelessWidget {
  const _CodeWindow();

  /// Rendered line-by-line so keywords, strings and comments can be coloured
  /// without pulling in a syntax-highlighting package.
  static const List<List<(String, _Tok)>> _lines = <List<(String, _Tok)>>[
    <(String, _Tok)>[
      ('class ', _Tok.keyword),
      ('ArunSuman ', _Tok.type),
      ('extends ', _Tok.keyword),
      ('Developer {', _Tok.type),
    ],
    <(String, _Tok)>[
      ('  final ', _Tok.keyword),
      ('role = ', _Tok.plain),
      ("'Flutter Developer'", _Tok.string),
      (';', _Tok.plain),
    ],
    <(String, _Tok)>[
      ('  final ', _Tok.keyword),
      ('shipped = ', _Tok.plain),
      ('6', _Tok.number),
      (';  ', _Tok.plain),
      ('// apps on Play Store', _Tok.comment),
    ],
    <(String, _Tok)>[('', _Tok.plain)],
    <(String, _Tok)>[
      ('  @override', _Tok.annotation),
    ],
    <(String, _Tok)>[
      ('  Widget ', _Tok.type),
      ('build(', _Tok.plain),
      ('BuildContext ', _Tok.type),
      ('context) {', _Tok.plain),
    ],
    <(String, _Tok)>[
      ('    return ', _Tok.keyword),
      ('ScalableApp', _Tok.type),
      ('(', _Tok.plain),
    ],
    <(String, _Tok)>[
      ('      state: ', _Tok.plain),
      ('Riverpod', _Tok.type),
      ('.', _Tok.plain),
      ('managed', _Tok.plain),
      (',', _Tok.plain),
    ],
    <(String, _Tok)>[
      ('      backend: ', _Tok.plain),
      ('Firebase', _Tok.type),
      ('.', _Tok.plain),
      ('realtime', _Tok.plain),
      (',', _Tok.plain),
    ],
    <(String, _Tok)>[
      ('      fps: ', _Tok.plain),
      ('60', _Tok.number),
      (',', _Tok.plain),
    ],
    <(String, _Tok)>[('    );', _Tok.plain)],
    <(String, _Tok)>[('  }', _Tok.plain)],
    <(String, _Tok)>[('}', _Tok.type)],
  ];

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;

    return GlassCard(
      interactive: false,
      padding: EdgeInsets.zero,
      borderRadius: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          // Title bar with traffic lights.
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.04)
                  : Colors.black.withValues(alpha: 0.03),
              border: Border(
                bottom: BorderSide(color: theme.colorScheme.outline),
              ),
            ),
            child: Row(
              children: <Widget>[
                for (final Color c in <Color>[
                  const Color(0xFFFF5F57),
                  const Color(0xFFFEBC2E),
                  const Color(0xFF28C840),
                ])
                  Padding(
                    padding: const EdgeInsets.only(right: 7),
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration:
                          BoxDecoration(shape: BoxShape.circle, color: c),
                    ),
                  ),
                const SizedBox(width: 10),
                Text(
                  'arun_suman.dart',
                  style: theme.textTheme.bodySmall?.copyWith(fontSize: 12),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                for (int i = 0; i < _lines.length; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2.5),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        SizedBox(
                          width: 26,
                          child: Text(
                            '${i + 1}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontSize: 11.5,
                              color: theme.colorScheme.onSurfaceVariant
                                  .withValues(alpha: 0.45),
                              fontFeatures: const <FontFeature>[
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                        Expanded(
                          child: RichText(
                            text: TextSpan(
                              children: <InlineSpan>[
                                for (final (String text, _Tok tok) in _lines[i])
                                  TextSpan(
                                    text: text,
                                    style: _styleFor(tok, theme),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  TextStyle _styleFor(_Tok token, ThemeData theme) {
    final bool isDark = theme.brightness == Brightness.dark;
    final TextStyle base = TextStyle(
      fontFamily: 'monospace',
      fontFamilyFallback: const <String>['Menlo', 'Consolas', 'monospace'],
      fontSize: 13,
      height: 1.5,
    );

    return switch (token) {
      _Tok.keyword => base.copyWith(
          color: isDark ? const Color(0xFFC792EA) : const Color(0xFF8B2FBF),
          fontWeight: FontWeight.w600,
        ),
      _Tok.type => base.copyWith(
          color: isDark ? const Color(0xFF64D2FF) : const Color(0xFF0B6FBF),
          fontWeight: FontWeight.w600,
        ),
      _Tok.string => base.copyWith(
          color: isDark ? const Color(0xFF7BD88F) : const Color(0xFF1F7A3D),
        ),
      _Tok.number => base.copyWith(
          color: isDark ? const Color(0xFFF6A55C) : const Color(0xFFB35309),
        ),
      _Tok.comment => base.copyWith(
          color: theme.colorScheme.onSurfaceVariant
              .withValues(alpha: isDark ? 0.6 : 0.75),
          fontStyle: FontStyle.italic,
        ),
      _Tok.annotation => base.copyWith(
          color: isDark ? const Color(0xFFF0B429) : const Color(0xFF9A6A00),
        ),
      _Tok.plain => base.copyWith(color: theme.colorScheme.onSurface),
    };
  }
}

enum _Tok { keyword, type, string, number, comment, annotation, plain }

/// Four headline numbers under the hero, each counting up on first view.
class _StatsStrip extends StatelessWidget {
  const _StatsStrip();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool compact = Responsive.isCompact(context);

    return RevealOnScroll(
      delay: const Duration(milliseconds: 380),
      child: GlassCard(
        interactive: false,
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 18 : 30,
          vertical: compact ? 22 : 26,
        ),
        child: Wrap(
          alignment: WrapAlignment.spaceEvenly,
          spacing: 24,
          runSpacing: 26,
          children: <Widget>[
            for (final StatItem stat in PortfolioData.stats)
              SizedBox(
                width: compact ? 130 : 190,
                child: Column(
                  children: <Widget>[
                    Icon(stat.icon, size: 20, color: theme.colorScheme.primary),
                    const SizedBox(height: 10),
                    AnimatedCounter(
                      value: stat.value,
                      prefix: stat.prefix,
                      suffix: stat.suffix,
                      style: theme.textTheme.displaySmall?.copyWith(
                        fontSize: compact ? 26 : 32,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      stat.label,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
