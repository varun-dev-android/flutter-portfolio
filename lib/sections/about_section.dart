import 'package:flutter/material.dart';

import '../core/utils/responsive.dart';
import '../data/portfolio_data.dart';
import '../widgets/animated/reveal_on_scroll.dart';
import '../widgets/glass_card.dart';
import '../widgets/section_shell.dart';
import '../widgets/show_more.dart';

/// Narrative introduction plus a quick-facts panel recruiters can scan in
/// a few seconds.
class AboutSection extends StatelessWidget {
  const AboutSection({super.key});

  @override
  Widget build(BuildContext context) {
    final bool compact = Responsive.isCompact(context);

    return SectionShell(
      id: 'about',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionHeader(
            eyebrow: 'About me',
            title: 'Flutter developer who ships to production',
            accent: 'ships to production',
            subtitle:
                'Not tutorials and side projects — apps with real users, real '
                'payments and real release cycles behind them.',
          ),
          const SizedBox(height: 44),
          if (compact)
            const Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _AboutNarrative(),
                SizedBox(height: 28),
                _QuickFacts(),
              ],
            )
          else
            const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(flex: 7, child: _AboutNarrative()),
                SizedBox(width: 40),
                Expanded(flex: 5, child: _QuickFacts()),
              ],
            ),
        ],
      ),
    );
  }
}

class _AboutNarrative extends StatelessWidget {
  const _AboutNarrative();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        ShowMoreColumn(
          visibleCount: Responsive.isMobile(context)
              ? 2
              : PortfolioData.aboutParagraphs.length,
          children: <Widget>[
            for (int i = 0; i < PortfolioData.aboutParagraphs.length; i++)
              RevealOnScroll(
                delay: Duration(milliseconds: 80 * i),
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: Text(
                    PortfolioData.aboutParagraphs[i],
                    style: theme.textTheme.bodyLarge,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        RevealOnScroll(
          delay: const Duration(milliseconds: 260),
          child: Container(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: theme.colorScheme.primary.withValues(alpha: 0.07),
              border: Border(
                left: BorderSide(color: theme.colorScheme.primary, width: 3),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(
                  Icons.format_quote_rounded,
                  size: 20,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'I would rather ship one feature that holds up under real '
                    'traffic than five that only work on a demo device.',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.onSurface,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _QuickFacts extends StatelessWidget {
  const _QuickFacts();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final List<MapEntry<String, String>> facts = PortfolioData
        .aboutFacts
        .entries
        .toList(growable: false);

    return RevealOnScroll(
      delay: const Duration(milliseconds: 140),
      child: GlassCard(
        interactive: false,
        padding: const EdgeInsets.all(26),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 60,
                  height: 60,
                  padding: const EdgeInsets.all(2.5),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: <Color>[
                        theme.colorScheme.primary,
                        theme.colorScheme.secondary,
                      ],
                    ),
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      PortfolioData.avatarAsset,
                      fit: BoxFit.cover,
                      cacheWidth: 180,
                      errorBuilder: (_, _, _) => Icon(
                        Icons.person_rounded,
                        color: theme.colorScheme.onPrimary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        PortfolioData.name,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Quick facts',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            for (int i = 0; i < facts.length; i++) ...<Widget>[
              _FactRow(label: facts[i].key, value: facts[i].value),
              if (i != facts.length - 1)
                Divider(
                  height: 22,
                  color: theme.colorScheme.outline.withValues(alpha: 0.6),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _FactRow extends StatelessWidget {
  const _FactRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SizedBox(
          width: 108,
          child: Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(fontSize: 12.5),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface,
              fontWeight: FontWeight.w500,
              fontSize: 13.5,
            ),
          ),
        ),
      ],
    );
  }
}
