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
import '../widgets/animated/scroll_linked.dart';
import '../widgets/live_phone/live_phone_demo.dart';
import '../widgets/tag_chip.dart';

/// Above-the-fold introduction: name, positioning line, calls to action and a
/// Flutter-themed code visual.
class HeroSection extends StatelessWidget {
  const HeroSection({super.key});

  @override
  Widget build(BuildContext context) {
    final bool compact = Responsive.isCompact(context);
    final double gutter = Responsive.gutter(context);
    final double minHeight = (MediaQuery.sizeOf(context).height - kNavBarHeight)
        .clamp(560.0, 980.0);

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
              constraints: const BoxConstraints(
                maxWidth: Responsive.maxContentWidth,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (compact)
                    Column(
                      children: <Widget>[
                        const _ExitDrift(child: _HeroCopy(centered: true)),
                        const SizedBox(height: 44),
                        const _TiltAway(child: _HeroVisual()),
                      ],
                    )
                  else
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: const <Widget>[
                        Expanded(flex: 6, child: _ExitDrift(child: _HeroCopy())),
                        SizedBox(width: 48),
                        Expanded(flex: 5, child: _TiltAway(child: _HeroVisual())),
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

/// As the hero scrolls away its copy drifts up a little faster than the page
/// and fades, so the next section seems to slide over it.
class _ExitDrift extends StatelessWidget {
  const _ExitDrift({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ScrollLinked(
      child: child,
      builder: (BuildContext context, double t, Widget? child) {
        final double p = (-t).clamp(0.0, 1.0);
        return Opacity(
          opacity: (1 - p * 1.25).clamp(0.0, 1.0),
          child: Transform.translate(offset: Offset(0, -p * 90), child: child),
        );
      },
    );
  }
}

/// The phone follows the scroll in 3D: it leans toward the reader while it
/// rises into view and tips back, shrinking, as it leaves.
class _TiltAway extends StatelessWidget {
  const _TiltAway({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ScrollLinked(
      child: child,
      builder: (BuildContext context, double t, Widget? child) {
        final double tilt = t.clamp(-1.0, 1.0);
        final double away = (-t).clamp(0.0, 1.0);
        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.0012)
            ..rotateX(tilt * 0.5)
            ..scaleByDouble(1 - away * 0.14, 1 - away * 0.14, 1, 1),
          child: Opacity(
            opacity: (1 - away * 1.1).clamp(0.0, 1.0),
            child: child,
          ),
        );
      },
    );
  }
}

class _HeroCopy extends StatelessWidget {
  const _HeroCopy({this.centered = false});

  final bool centered;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final CrossAxisAlignment align = centered
        ? CrossAxisAlignment.center
        : CrossAxisAlignment.start;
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
        RevealOnScroll(
          scaleFrom: 0.8,
          offsetY: 0,
          child: _HeroAvatar(size: centered ? 104 : 112),
        ),
        const SizedBox(height: 22),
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
          child: Responsive.isMobile(context)
              ? const _MobileActions()
              : Wrap(
                  spacing: 14,
                  runSpacing: 14,
                  alignment: centered
                      ? WrapAlignment.center
                      : WrapAlignment.start,
                  children: <Widget>[
                    PrimaryButton(
                      label: 'View My Projects',
                      icon: Icons.grid_view_rounded,
                      onPressed: () => SectionScope.read(
                        context,
                      ).scrollTo('projects', navBarHeight: kNavBarHeight),
                    ),
                    const _DownloadResumeButton(),
                    GhostButton(
                      label: 'Contact Me',
                      icon: Icons.mail_outline_rounded,
                      onPressed: () => SectionScope.read(
                        context,
                      ).scrollTo('contact', navBarHeight: kNavBarHeight),
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}

/// Phone layout for the calls to action: the primary action full width, the
/// two secondary ones sharing a row, so the buttons do not fill the screen.
class _MobileActions extends StatelessWidget {
  const _MobileActions();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        PrimaryButton(
          label: 'View My Projects',
          icon: Icons.grid_view_rounded,
          expand: true,
          onPressed: () => SectionScope.read(
            context,
          ).scrollTo('projects', navBarHeight: kNavBarHeight),
        ),
        const SizedBox(height: 12),
        Row(
          children: <Widget>[
            const Expanded(child: _DownloadResumeButton(compact: true)),
            const SizedBox(width: 12),
            Expanded(
              child: GhostButton(
                label: 'Contact',
                icon: Icons.mail_outline_rounded,
                expand: true,
                onPressed: () => SectionScope.read(
                  context,
                ).scrollTo('contact', navBarHeight: kNavBarHeight),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Profile photo inside a slowly turning violet-to-rose ring, with a mint
/// "available" dot.
class _HeroAvatar extends StatefulWidget {
  const _HeroAvatar({required this.size});

  final double size;

  @override
  State<_HeroAvatar> createState() => _HeroAvatarState();
}

class _HeroAvatarState extends State<_HeroAvatar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 8),
  )..repeat();

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final double size = widget.size;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: <Widget>[
          // Soft glow behind the ring.
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: AppColors.brand.withValues(alpha: 0.35),
                    blurRadius: 30,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
            ),
          ),
          Positioned.fill(
            child: RotationTransition(
              turns: _spin,
              child: const DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: SweepGradient(
                    colors: <Color>[
                      AppColors.brand,
                      AppColors.brandAccent,
                      AppColors.accentPeach,
                      AppColors.accentMint,
                      AppColors.brand,
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: theme.scaffoldBackgroundColor,
                ),
                child: ClipOval(
                  child: Image.asset(
                    PortfolioData.avatarAsset,
                    fit: BoxFit.cover,
                    cacheWidth: 320,
                    errorBuilder: (_, _, _) => Container(
                      color: AppColors.brand,
                      alignment: Alignment.center,
                      child: const Text(
                        'AS',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            right: size * 0.06,
            bottom: size * 0.06,
            child: Container(
              width: size * 0.2,
              height: size * 0.2,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.accentMint,
                border: Border.all(
                  color: theme.scaffoldBackgroundColor,
                  width: 3,
                ),
              ),
            ),
          ),
        ],
      ),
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
    _rotation = Timer.periodic(const Duration(milliseconds: 2600), (_) {
      if (!mounted) return;
      setState(() {
        _index = (_index + 1) % PortfolioData.heroRotatingTitles.length;
      });
    });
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
          shaderCallback: (Rect bounds) => AppColors.headlineGradientFor(
            theme.brightness,
          ).createShader(bounds),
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
  const _DownloadResumeButton({this.compact = false});

  /// Shorter label and full width, for the phone button row.
  final bool compact;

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
      label: _busy
          ? 'Preparing…'
          : (widget.compact ? 'Resume' : 'Download Resume'),
      icon: Icons.file_download_outlined,
      expand: widget.compact,
      onPressed: _busy ? null : _download,
    );
  }
}

/// A live Flutter app running in a drawn phone, with a caption inviting the
/// visitor to use it and the core stack as chips underneath.
class _HeroVisual extends StatelessWidget {
  const _HeroVisual();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return RevealOnScroll(
      delay: const Duration(milliseconds: 260),
      offsetY: 36,
      child: Column(
        children: <Widget>[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              color: theme.colorScheme.primary.withValues(alpha: 0.1),
              border: Border.all(
                color: theme.colorScheme.primary.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  Icons.touch_app_outlined,
                  size: 15,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 7),
                Flexible(
                  child: Text(
                    PortfolioData.phoneDemoCaption,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.primary,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const LivePhoneDemo(),
          const SizedBox(height: 24),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: <Widget>[
              for (final Skill skill in PortfolioData.heroSkillChips)
                TagChip(
                  label: skill.name,
                  icon: skill.icon,
                  logo: skill.logo,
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
