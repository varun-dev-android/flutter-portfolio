import 'package:flutter/material.dart';

import '../core/utils/launcher.dart';
import '../core/utils/responsive.dart';
import '../data/models.dart';
import '../data/portfolio_data.dart';
import '../widgets/show_more.dart';
import '../widgets/animated/hover_builder.dart';
import '../widgets/animated/reveal_on_scroll.dart';
import '../widgets/glass_card.dart';
import '../widgets/section_shell.dart';
import '../widgets/tag_chip.dart';

/// Vertical timeline of professional roles.
class ExperienceSection extends StatelessWidget {
  const ExperienceSection({super.key});

  @override
  Widget build(BuildContext context) {
    return SectionShell(
      id: 'experience',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionHeader(
            eyebrow: 'Experience',
            title: 'Where I have been building',
            accent: 'building',
            subtitle:
                'Production Flutter work across astrology platforms and '
                'e-commerce app builders.',
          ),
          const SizedBox(height: 44),
          for (int i = 0; i < PortfolioData.experience.length; i++)
            _TimelineEntry(
              item: PortfolioData.experience[i],
              isLast: i == PortfolioData.experience.length - 1,
              index: i,
            ),
        ],
      ),
    );
  }
}

class _TimelineEntry extends StatelessWidget {
  const _TimelineEntry({
    required this.item,
    required this.isLast,
    required this.index,
  });

  final ExperienceItem item;
  final bool isLast;
  final int index;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool compact = Responsive.isMobile(context);

    return RevealOnScroll(
      delay: Duration(milliseconds: 80 * index),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            // Timeline rail: dot + connecting line.
            SizedBox(
              width: compact ? 30 : 44,
              child: Column(
                children: <Widget>[
                  const SizedBox(height: 24),
                  Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: theme.colorScheme.primary,
                      border: Border.all(
                        color: theme.scaffoldBackgroundColor,
                        width: 3,
                      ),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: theme.colorScheme.primary.withValues(
                            alpha: 0.45,
                          ),
                          blurRadius: 12,
                        ),
                      ],
                    ),
                  ),
                  if (!isLast)
                    Expanded(
                      child: Container(
                        width: 2,
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        color: theme.colorScheme.outline.withValues(alpha: 0.8),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(bottom: isLast ? 0 : 26),
                child: GlassCard(
                  interactive: false,
                  padding: EdgeInsets.all(compact ? 20 : 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Wrap(
                        spacing: 12,
                        runSpacing: 10,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: <Widget>[
                          Text(
                            item.role,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontSize: compact ? 19 : 22,
                            ),
                          ),
                          if (item.isCurrent)
                            const TagChip(
                              label: 'Current',
                              icon: Icons.circle,
                              dense: true,
                              filled: true,
                              color: Color(0xFF2DD4A7),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 16,
                        runSpacing: 6,
                        children: <Widget>[
                          _MetaLine(
                            icon: Icons.apartment_rounded,
                            text: item.company,
                            emphasise: true,
                            url: item.companyUrl,
                          ),
                          _MetaLine(
                            icon: Icons.calendar_today_outlined,
                            text: item.period,
                          ),
                          _MetaLine(
                            icon: Icons.place_outlined,
                            text: item.location,
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      ShowMoreColumn(
                        visibleCount: Responsive.isMobile(context)
                            ? 4
                            : item.highlights.length,
                        moreLabel: 'Show all highlights',
                        children: <Widget>[
                          for (final String highlight in item.highlights)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Padding(
                                    padding: const EdgeInsets.only(top: 7),
                                    child: Icon(
                                      Icons.check_circle_outline_rounded,
                                      size: 15,
                                      color: theme.colorScheme.primary,
                                    ),
                                  ),
                                  const SizedBox(width: 11),
                                  Expanded(
                                    child: Text(
                                      highlight,
                                      style: theme.textTheme.bodyMedium,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetaLine extends StatelessWidget {
  const _MetaLine({
    required this.icon,
    required this.text,
    this.emphasise = false,
    this.url,
  });

  final IconData icon;
  final String text;
  final bool emphasise;

  /// When set, the line becomes a link — used for the employer website.
  final String? url;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool linked = url != null && url!.isNotEmpty;

    return HoverBuilder(
      enabled: linked,
      onTap: linked ? () => Launcher.open(context, url) : null,
      builder: (BuildContext context, bool hovered) {
        final Color color = emphasise || hovered
            ? theme.colorScheme.primary
            : theme.colorScheme.onSurfaceVariant;

        return Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 7),
            Flexible(
              child: Text(
                text,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontSize: 13,
                  fontWeight: emphasise ? FontWeight.w600 : FontWeight.w400,
                  color: color,
                  decoration: linked && hovered
                      ? TextDecoration.underline
                      : null,
                  decorationColor: color,
                ),
              ),
            ),
            if (linked) ...<Widget>[
              const SizedBox(width: 5),
              Icon(Icons.arrow_outward_rounded, size: 11, color: color),
            ],
          ],
        );
      },
    );
  }
}
