import 'package:flutter/material.dart';

import '../core/utils/responsive.dart';
import '../data/models.dart';
import '../data/portfolio_data.dart';
import '../widgets/animated/reveal_on_scroll.dart';
import '../widgets/glass_card.dart';
import '../widgets/section_shell.dart';
import '../widgets/tag_chip.dart';

/// How an engagement runs, from the first client call to post-launch support,
/// plus the AI tools that speed up the build in between.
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
            eyebrow: 'How I work',
            title: 'Clear communication, from first call to launch',
            subtitle:
                'I talk to clients directly: calls, meetings and demos. Nobody '
                'has to wonder where their app stands.',
          ),
          const SizedBox(height: 44),
          ResponsiveWrapGrid(
            columns: columns,
            spacing: 18,
            runSpacing: 18,
            children: <Widget>[
              for (int i = 0; i < steps.length; i++)
                RevealOnScroll(
                  delay: Duration(milliseconds: 70 * (i % columns)),
                  child: _StepCard(step: steps[i], number: i + 1),
                ),
            ],
          ),
          const SizedBox(height: 22),
          const RevealOnScroll(child: _AiToolkit()),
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

    return GlassCard(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: theme.colorScheme.primary.withValues(alpha: 0.14),
                ),
                child: Icon(
                  step.icon,
                  size: 20,
                  color: theme.colorScheme.primary,
                ),
              ),
              const Spacer(),
              Text(
                number.toString().padLeft(2, '0'),
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontSize: 26,
                  color: theme.colorScheme.onSurfaceVariant
                      .withValues(alpha: 0.35),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            step.title,
            style: theme.textTheme.titleLarge?.copyWith(fontSize: 16.5),
          ),
          const SizedBox(height: 8),
          Text(step.description, style: theme.textTheme.bodyMedium),
        ],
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
