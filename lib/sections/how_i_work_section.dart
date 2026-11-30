import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../core/utils/responsive.dart';
import '../data/models.dart';
import '../data/portfolio_data.dart';
import '../widgets/animated/reveal_on_scroll.dart';
import '../widgets/animated/scroll_linked.dart';
import '../widgets/glass_card.dart';
import '../widgets/section_shell.dart';
import '../widgets/tag_chip.dart';

/// The non-code half of the job, told with illustrations a recruiter can
/// read at a glance: client meetings, leading the team, AI-assisted building
/// and a happy launch. The AI toolkit closes the section.
class HowIWorkSection extends StatelessWidget {
  const HowIWorkSection({super.key});

  @override
  Widget build(BuildContext context) {
    final int columns = Responsive.gridColumns(
      context,
      mobile: 1,
      tablet: 2,
      desktop: 4,
    );
    final List<ProcessStep> steps = PortfolioData.processSteps;

    return SectionShell(
      id: 'how-i-work',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionHeader(
            eyebrow: 'Beyond the code',
            title: 'Client meetings, team leadership & AI-powered delivery',
            accent: 'AI-powered delivery',
            subtitle:
                'I talk to clients directly, keep the team on track and use AI '
                'to deliver faster. Every project ends with a happy launch.',
          ),
          const SizedBox(height: 40),
          ResponsiveWrapGrid(
            columns: columns,
            spacing: 18,
            runSpacing: 18,
            children: <Widget>[
              for (int i = 0; i < steps.length; i++)
                RevealOnScroll(
                  delay: Duration(milliseconds: 90 * (i % columns)),
                  scaleFrom: 0.92,
                  offsetY: 34,
                  duration: const Duration(milliseconds: 720),
                  child: _StepCard(step: steps[i], number: i + 1),
                ),
            ],
          ),
          const SizedBox(height: 22),
          const RevealOnScroll(scaleFrom: 0.96, child: _AiToolkit()),
        ],
      ),
    );
  }
}

class _StepCard extends StatelessWidget {
  const _StepCard({required this.step, required this.number});

  final ProcessStep step;
  final int number;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;

    return GlassCard(
      padding: EdgeInsets.zero,
      borderRadius: 22,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(21)),
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: <Color>[
                    step.tint.withValues(alpha: isDark ? 0.22 : 0.12),
                    step.tint.withValues(alpha: isDark ? 0.06 : 0.03),
                  ],
                ),
              ),
              child: AspectRatio(
                aspectRatio: 4 / 3,
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: FloatingIllustration(
                    asset: step.illustration,
                    semanticLabel: step.title,
                    phase: number / 4,
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: step.tint.withValues(alpha: 0.13),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'STEP ${number.toString().padLeft(2, '0')}',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: step.tint,
                          fontSize: 11,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Icon(step.icon, size: 20, color: step.tint),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  step.title,
                  style: theme.textTheme.titleLarge?.copyWith(fontSize: 17.5),
                ),
                const SizedBox(height: 8),
                Text(step.description, style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// An SVG scene that drifts up and down on a slow loop, so the illustrations
/// feel alive without demanding attention.
class FloatingIllustration extends StatefulWidget {
  const FloatingIllustration({
    super.key,
    required this.asset,
    this.semanticLabel,
    this.phase = 0,
    this.amplitude = 6,
  });

  final String asset;
  final String? semanticLabel;

  /// 0..1 offset into the loop, so neighbouring cards are out of step.
  final double phase;

  /// Peak travel in logical pixels.
  final double amplitude;

  @override
  State<FloatingIllustration> createState() => _FloatingIllustrationState();
}

class _FloatingIllustrationState extends State<FloatingIllustration>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3600),
    value: widget.phase % 1,
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Parallax: the scene lags behind the page, so it reads as a layer set
    // back inside its card.
    return ScrollLinked(
      builder: (BuildContext context, double t, Widget? child) =>
          Transform.translate(
        offset: Offset(0, -t.clamp(-1.0, 1.0) * 18),
        child: child,
      ),
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _controller,
        child: SvgPicture.asset(
          widget.asset,
          fit: BoxFit.contain,
          semanticsLabel: widget.semanticLabel,
        ),
        builder: (BuildContext context, Widget? child) {
          final double wave = math.sin(_controller.value * math.pi * 2);
          return Transform.translate(
            offset: Offset(0, wave * widget.amplitude),
            child: child,
          );
        },
        ),
      ),
    );
  }
}

/// The AI tools in daily use, pulled from the skills data so the two lists
/// can never disagree.
class _AiToolkit extends StatelessWidget {
  const _AiToolkit();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool compact = Responsive.isMobile(context);
    final List<Skill> tools = PortfolioData.skillGroups
        .firstWhere((SkillGroup g) => g.title == 'AI-Assisted Development')
        .skills;

    final Widget copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Row(
          children: <Widget>[
            Icon(
              Icons.auto_awesome_outlined,
              size: 18,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(width: 8),
            Text('My AI toolkit', style: theme.textTheme.titleMedium),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Used every day to prototype, debug and review faster. I review '
          'every change myself before it ships.',
          style: theme.textTheme.bodyMedium,
        ),
      ],
    );

    final Widget chips = Wrap(
      spacing: 10,
      runSpacing: 10,
      children: <Widget>[
        for (final Skill tool in tools)
          TagChip(
            label: tool.name,
            icon: tool.icon,
            logo: tool.logo,
            color: tool.color,
            filled: true,
          ),
      ],
    );

    return GlassCard(
      interactive: false,
      padding: const EdgeInsets.all(24),
      child: compact
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[copy, const SizedBox(height: 18), chips],
            )
          : Row(
              children: <Widget>[
                Expanded(flex: 5, child: copy),
                const SizedBox(width: 28),
                Expanded(flex: 6, child: chips),
              ],
            ),
    );
  }
}
