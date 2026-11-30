import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/utils/responsive.dart';
import '../core/utils/section_navigator.dart';
import '../data/models.dart';
import '../data/portfolio_data.dart';
import '../navigation/top_nav_bar.dart';
import '../widgets/animated/animated_counter.dart';
import '../widgets/animated/hover_builder.dart';
import '../widgets/animated/reveal_on_scroll.dart';
import '../widgets/buttons.dart';
import '../widgets/glass_card.dart';
import '../widgets/section_shell.dart';
import 'project_showcase.dart';

/// Project showcase.
///
/// Each project gets a full-width row — a paged screenshot gallery on one
/// side, the write-up on the other, with the sides alternating down the page.
/// Uniform cards were fine when every project was a generated mockup, but now
/// that most have real store screenshots the artwork deserves the room: a
/// gallery at this size is legible, where a thumbnail in a grid was not.
class ProjectsSection extends StatefulWidget {
  const ProjectsSection({super.key});

  @override
  State<ProjectsSection> createState() => _ProjectsSectionState();
}

class _ProjectsSectionState extends State<ProjectsSection> {
  static const String _all = 'All';

  String _filter = _all;

  /// Filter chips are derived from the projects themselves, so adding a
  /// project with a new technology needs no change here.
  List<String> get _filters {
    const List<String> preferred = <String>[
      'Flutter',
      'Firebase',
      'REST API',
      'Shopify',
      'Payment Gateways',
    ];

    final Set<String> present =
        PortfolioData.projects.expand((Project p) => p.technologies).toSet();

    return <String>[_all, ...preferred.where(present.contains)];
  }

  List<Project> get _visibleProjects {
    if (_filter == _all) return PortfolioData.projects;
    return PortfolioData.projects
        .where((Project p) => p.technologies.contains(_filter))
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final List<Project> projects = _visibleProjects;

    return SectionShell(
      id: 'projects',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionHeader(
            eyebrow: 'Projects',
            title: 'Apps I have designed, built and shipped',
            accent: 'shipped',
            subtitle:
                'Live on the Google Play Store, the Shopify App Store and the '
                'WordPress plugin directory — astrology consultation '
                'platforms, e-commerce app builders and workforce tools.',
          ),
          const SizedBox(height: 30),
          RevealOnScroll(
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _filters
                  .map((String f) => _FilterChip(
                        label: f,
                        isActive: _filter == f,
                        onTap: () => setState(() => _filter = f),
                      ))
                  .toList(growable: false),
            ),
          ),
          const SizedBox(height: 20),
          for (int i = 0; i < projects.length; i++)
            ProjectShowcase(
              // Rebuild from scratch when the filter changes so the reveal
              // animation replays for the newly shown set.
              key: ValueKey<String>('$_filter-${projects[i].name}'),
              project: projects[i],
              index: i,
              // Alternate which side the gallery sits on.
              mirrored: i.isOdd,
            ),
          const SizedBox(height: 20),
          const _ProjectsTally(),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return HoverBuilder(
      onTap: onTap,
      builder: (BuildContext context, bool hovered) {
        final bool lit = isActive || hovered;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            gradient: isActive ? AppColors.primaryGradient : null,
            color: isActive
                ? null
                : theme.colorScheme.surface.withValues(alpha: 0.4),
            border: Border.all(
              color: lit
                  ? theme.colorScheme.primary.withValues(alpha: 0.6)
                  : theme.colorScheme.outline,
            ),
          ),
          child: Text(
            label,
            style: theme.textTheme.labelLarge?.copyWith(
              fontSize: 13,
              color: isActive
                  ? Colors.white
                  : (hovered
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurfaceVariant),
            ),
          ),
        );
      },
    );
  }
}

/// "20+ Projects Completed" banner closing the section.
class _ProjectsTally extends StatelessWidget {
  const _ProjectsTally();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool compact = Responsive.isCompact(context);

    final Widget headline = Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        ShaderMask(
          shaderCallback: (Rect bounds) =>
              AppColors.headlineGradientFor(theme.brightness)
                  .createShader(bounds),
          child: AnimatedCounter(
            value: 20,
            suffix: '+',
            style: theme.textTheme.displayMedium?.copyWith(
              fontSize: compact ? 46 : 62,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                'Projects',
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.headlineSmall
                    ?.copyWith(fontSize: compact ? 18 : 22),
              ),
              Text(
                'Completed',
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontSize: compact ? 18 : 22,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );

    final Widget copy = Column(
      crossAxisAlignment:
          compact ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          'The showcase above is a selection.',
          textAlign: compact ? TextAlign.center : TextAlign.start,
          style: theme.textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        Text(
          'Across client work and internal products I have delivered 20+ '
          'projects — from full consumer apps to focused integrations and '
          'feature builds.',
          textAlign: compact ? TextAlign.center : TextAlign.start,
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 20),
        PrimaryButton(
          label: 'Discuss a project',
          icon: Icons.arrow_forward_rounded,
          onPressed: () => SectionScope.read(context)
              .scrollTo('contact', navBarHeight: kNavBarHeight),
        ),
      ],
    );

    return RevealOnScroll(
      child: GlassCard(
        interactive: false,
        padding: EdgeInsets.all(compact ? 26 : 40),
        child: compact
            ? Column(
                children: <Widget>[
                  headline,
                  const SizedBox(height: 26),
                  copy,
                ],
              )
            : Row(
                children: <Widget>[
                  headline,
                  const SizedBox(width: 44),
                  Expanded(child: copy),
                ],
              ),
      ),
    );
  }
}
