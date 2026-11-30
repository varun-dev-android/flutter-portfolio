import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/responsive.dart';
import '../data/models.dart';
import '../data/portfolio_data.dart';
import '../widgets/animated/reveal_on_scroll.dart';
import '../widgets/glass_card.dart';
import '../widgets/section_shell.dart';

/// The recruiter-facing argument: six concrete reasons, each tied to something
/// verifiable from the work history rather than an adjective.
class WhyHireMeSection extends StatelessWidget {
  const WhyHireMeSection({super.key});

  @override
  Widget build(BuildContext context) {
    final int columns = Responsive.gridColumns(
      context,
      mobile: 1,
      tablet: 2,
      desktop: 3,
    );

    // An espresso band in the middle of the light page: the dark theme
    // supplies matching card and text colours for everything inside it.
    return Theme(
      data: AppTheme.dark(),
      child: SectionShell(
        id: 'why-hire-me',
        background: AppColors.espresso,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            const SectionHeader(
              eyebrow: 'Why hire me',
              title: 'Hire the developer who has already shipped',
              accent: 'already shipped',
              alignment: CrossAxisAlignment.center,
              subtitle:
                  'Six reasons backed by shipped apps, live users and measured '
                  'results — not adjectives.',
            ),
            const SizedBox(height: 44),
            ResponsiveWrapGrid(
              columns: columns,
              spacing: 22,
              runSpacing: 22,
              children: <Widget>[
                for (int i = 0; i < PortfolioData.valueProps.length; i++)
                  RevealOnScroll(
                    scaleFrom: 0.9,
                    delay: Duration(milliseconds: 60 * (i % columns)),
                    child: _ValueCard(prop: PortfolioData.valueProps[i]),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ValueCard extends StatelessWidget {
  const _ValueCard({required this.prop});

  final ValueProp prop;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return GlassCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[
                  theme.colorScheme.primary.withValues(alpha: 0.28),
                  theme.colorScheme.secondary.withValues(alpha: 0.14),
                ],
              ),
            ),
            child: Icon(prop.icon, size: 20, color: theme.colorScheme.primary),
          ),
          const SizedBox(height: 18),
          Text(
            prop.title,
            style: theme.textTheme.titleLarge?.copyWith(fontSize: 16.5),
          ),
          const SizedBox(height: 9),
          Text(prop.description, style: theme.textTheme.bodyMedium),
        ],
      ),
    );
  }
}
