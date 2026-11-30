import 'package:flutter/material.dart';

import '../core/utils/responsive.dart';
import '../data/models.dart';
import '../data/portfolio_data.dart';
import '../widgets/animated/reveal_on_scroll.dart';
import '../widgets/glass_card.dart';
import '../widgets/section_shell.dart';
import '../widgets/tag_chip.dart';

/// Formal qualifications.
class EducationSection extends StatelessWidget {
  const EducationSection({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool compact = Responsive.isCompact(context);

    return SectionShell(
      id: 'education',
      background: theme.colorScheme.surfaceContainerHighest
          .withValues(alpha: theme.brightness == Brightness.dark ? 0.35 : 0.5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionHeader(
            eyebrow: 'Education',
            title: 'Academic background',
            accent: 'background',
          ),
          const SizedBox(height: 40),
          for (final EducationItem item in PortfolioData.education)
            RevealOnScroll(
              child: GlassCard(
                interactive: false,
                padding: EdgeInsets.all(compact ? 24 : 32),
                child: compact
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const _DegreeBadge(),
                          const SizedBox(height: 18),
                          _EducationCopy(item: item),
                        ],
                      )
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const _DegreeBadge(),
                          const SizedBox(width: 24),
                          Expanded(child: _EducationCopy(item: item)),
                        ],
                      ),
              ),
            ),
        ],
      ),
    );
  }
}

class _DegreeBadge extends StatelessWidget {
  const _DegreeBadge();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: theme.colorScheme.primary.withValues(alpha: 0.14),
        border: Border.all(
          color: theme.colorScheme.primary.withValues(alpha: 0.3),
        ),
      ),
      child: Icon(
        Icons.school_outlined,
        size: 26,
        color: theme.colorScheme.primary,
      ),
    );
  }
}

class _EducationCopy extends StatelessWidget {
  const _EducationCopy({required this.item});

  final EducationItem item;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          item.degree,
          style: theme.textTheme.headlineSmall?.copyWith(fontSize: 20),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: <Widget>[
            TagChip(
              label: item.institution,
              icon: Icons.account_balance_outlined,
              dense: true,
              filled: true,
            ),
            TagChip(
              label: item.period,
              icon: Icons.calendar_today_outlined,
              dense: true,
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(item.description, style: theme.textTheme.bodyMedium),
      ],
    );
  }
}
