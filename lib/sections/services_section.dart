import 'package:flutter/material.dart';

import '../core/utils/responsive.dart';
import '../data/models.dart';
import '../data/portfolio_data.dart';
import '../widgets/animated/hover_builder.dart';
import '../widgets/animated/reveal_on_scroll.dart';
import '../widgets/glass_card.dart';
import 'how_i_work_section.dart' show FloatingIllustration;
import '../widgets/section_shell.dart';

/// What I can be hired to do, expressed as concrete deliverables rather than
/// generic service copy.
class ServicesSection extends StatelessWidget {
  const ServicesSection({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final int columns = Responsive.gridColumns(
      context,
      mobile: 1,
      tablet: 2,
      desktop: 3,
    );

    return SectionShell(
      id: 'services',
      background: theme.colorScheme.surfaceContainerHighest.withValues(
        alpha: theme.brightness == Brightness.dark ? 0.35 : 0.5,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionHeader(
            eyebrow: 'Services',
            title: 'What I can build for you',
            accent: 'for you',
            subtitle:
                'End-to-end mobile delivery — from the first widget to the '
                'Play Store release.',
          ),
          const SizedBox(height: 44),
          ResponsiveWrapGrid(
            columns: columns,
            spacing: 22,
            runSpacing: 22,
            children: <Widget>[
              for (int i = 0; i < PortfolioData.services.length; i++)
                RevealOnScroll(
                  scaleFrom: 0.92,
                  delay: Duration(milliseconds: 60 * (i % columns)),
                  child: _ServiceCard(
                    service: PortfolioData.services[i],
                    index: i,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({required this.service, required this.index});

  final ServiceItem service;
  final int index;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return HoverBuilder(
      builder: (BuildContext context, bool hovered) {
        return GlassCard(
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (service.illustration != null)
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(19),
                  ),
                  child: ColoredBox(
                    color: theme.colorScheme.primary.withValues(
                      alpha: hovered ? 0.09 : 0.05,
                    ),
                    child: AspectRatio(
                      aspectRatio: 320 / 220,
                      child: AnimatedScale(
                        duration: const Duration(milliseconds: 320),
                        curve: Curves.easeOutCubic,
                        scale: hovered ? 1.05 : 1,
                        child: FloatingIllustration(
                          asset: service.illustration!,
                          semanticLabel: service.title,
                          phase: index / 6,
                          amplitude: 4,
                        ),
                      ),
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.all(26),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 240),
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(13),
                            color: theme.colorScheme.primary.withValues(
                              alpha: hovered ? 0.22 : 0.12,
                            ),
                            border: Border.all(
                              color: theme.colorScheme.primary.withValues(
                                alpha: hovered ? 0.5 : 0.24,
                              ),
                            ),
                          ),
                          child: Icon(
                            service.icon,
                            size: 22,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                        const Spacer(),
                        // Quiet index marker for visual rhythm across the grid.
                        Text(
                          '0${index + 1}',
                          style: theme.textTheme.displaySmall?.copyWith(
                            fontSize: 26,
                            color: theme.colorScheme.onSurfaceVariant
                                .withValues(alpha: hovered ? 0.28 : 0.16),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text(
                      service.title,
                      style: theme.textTheme.titleLarge?.copyWith(fontSize: 17),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      service.description,
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 18),
                    Divider(
                      color: theme.colorScheme.outline.withValues(alpha: 0.7),
                    ),
                    const SizedBox(height: 14),
                    for (final String item in service.deliverables)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 9),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Icon(
                              Icons.arrow_right_rounded,
                              size: 18,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                item,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontSize: 13,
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
      },
    );
  }
}
