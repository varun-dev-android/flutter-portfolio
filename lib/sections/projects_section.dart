import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/utils/launcher.dart';
import '../core/utils/responsive.dart';
import '../core/utils/section_navigator.dart';
import '../data/models.dart';
import '../data/portfolio_data.dart';
import '../navigation/top_nav_bar.dart';
import '../widgets/animated/animated_counter.dart';
import '../widgets/animated/hover_builder.dart';
import '../widgets/animated/reveal_on_scroll.dart';
import '../widgets/animated/scroll_linked.dart';
import '../widgets/buttons.dart';
import '../widgets/glass_card.dart';
import '../widgets/project_gallery.dart';
import '../widgets/section_shell.dart';
import '../widgets/tag_chip.dart';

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

/// One project laid out as a full-width row: gallery on one side, write-up on
/// the other. Stacks vertically on compact layouts.
class ProjectShowcase extends StatelessWidget {
  const ProjectShowcase({
    super.key,
    required this.project,
    required this.index,
    this.mirrored = false,
  });

  final Project project;
  final int index;

  /// Puts the gallery on the right instead of the left.
  final bool mirrored;

  @override
  Widget build(BuildContext context) {
    final bool compact = Responsive.isCompact(context);
    final double galleryHeight = Responsive.value<double>(
      context,
      mobile: 340,
      tablet: 400,
      desktop: 440,
    );

    final Widget gallery = ScrollLinked(
      // The gallery moves a touch against the scroll, separating it from
      // the text beside it.
      builder: (BuildContext context, double t, Widget? child) =>
          Transform.translate(
        offset: Offset(0, -t.clamp(-1.0, 1.0) * 34),
        child: child,
      ),
      child: ProjectGallery(
        project: project,
        height: galleryHeight,
      ),
    );
    final Widget details = _ProjectDetails(project: project, index: index);

    return RevealOnScroll(
      offsetY: 34,
      // Alternate sides, so the list reads like a zig-zag as it scrolls in.
      offsetX: index.isEven ? -56 : 56,
      child: Padding(
        padding: EdgeInsets.only(bottom: compact ? 56 : 84),
        child: compact
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  gallery,
                  const SizedBox(height: 28),
                  details,
                ],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  if (!mirrored) ...<Widget>[
                    Expanded(flex: 6, child: gallery),
                    const SizedBox(width: 52),
                    Expanded(flex: 5, child: details),
                  ] else ...<Widget>[
                    Expanded(flex: 5, child: details),
                    const SizedBox(width: 52),
                    Expanded(flex: 6, child: gallery),
                  ],
                ],
              ),
      ),
    );
  }
}

class _ProjectDetails extends StatelessWidget {
  const _ProjectDetails({required this.project, required this.index});

  final Project project;
  final int index;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool compact = Responsive.isCompact(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Row(
          children: <Widget>[
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(13),
                color: project.accent.withValues(alpha: 0.16),
                border: Border.all(
                  color: project.accent.withValues(alpha: 0.32),
                ),
              ),
              child: Icon(project.icon, size: 21, color: project.accent),
            ),
            const SizedBox(width: 14),
            // Quiet ordinal, echoing the services grid.
            Text(
              index < 9 ? '0${index + 1}' : '${index + 1}',
              style: theme.textTheme.displaySmall?.copyWith(
                fontSize: 22,
                color: theme.colorScheme.onSurfaceVariant
                    .withValues(alpha: 0.30),
              ),
            ),
            const Spacer(),
            if (project.metric != null)
              Flexible(
                child: TagChip(
                  label: project.metric!,
                  icon: Icons.trending_up_rounded,
                  color: project.accent,
                  filled: true,
                  dense: true,
                ),
              ),
          ],
        ),
        const SizedBox(height: 18),
        Text(
          project.name,
          style: theme.textTheme.displaySmall?.copyWith(
            fontSize: compact ? 26 : 32,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          project.tagline,
          style: theme.textTheme.titleMedium?.copyWith(
            color: project.accent,
            fontSize: 14.5,
          ),
        ),
        const SizedBox(height: 16),
        Text(project.description, style: theme.textTheme.bodyLarge),
        const SizedBox(height: 22),
        _Label(text: 'Key features'),
        const SizedBox(height: 12),
        for (final String feature in project.features)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Icon(
                    Icons.check_rounded,
                    size: 14,
                    color: project.accent,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    feature,
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 16),
        _Label(text: 'Built with'),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: project.technologies
              .map((String t) => TagChip(label: t, dense: true))
              .toList(growable: false),
        ),
        const SizedBox(height: 24),
        if (project.links.isEmpty)
          Tooltip(
            message: 'This project has no public listing',
            child: Opacity(
              opacity: 0.5,
              child: GhostButton(label: 'Not public', onPressed: null),
            ),
          )
        else
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: <Widget>[
              for (int i = 0; i < project.links.length; i++)
                _LinkButton(
                  link: project.links[i],
                  accent: project.accent,
                  // Only the first destination gets the filled treatment.
                  primary: i == 0,
                ),
            ],
          ),
      ],
    );
  }
}

class _Label extends StatelessWidget {
  const _Label({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: Theme.of(context).textTheme.labelMedium?.copyWith(
            fontSize: 10.5,
            letterSpacing: 1.2,
          ),
    );
  }
}

class _LinkButton extends StatelessWidget {
  const _LinkButton({
    required this.link,
    required this.accent,
    required this.primary,
  });

  final ProjectLink link;
  final Color accent;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool enabled = link.url.isNotEmpty;

    return HoverBuilder(
      enabled: enabled,
      onTap: enabled ? () => Launcher.open(context, link.url) : null,
      builder: (BuildContext context, bool hovered) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          transform: Matrix4.translationValues(0, hovered ? -2 : 0, 0),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: primary
                ? accent.withValues(alpha: hovered ? 0.92 : 0.18)
                : (hovered ? accent.withValues(alpha: 0.12) : null),
            border: Border.all(
              color: enabled
                  ? accent.withValues(alpha: hovered ? 0.9 : 0.36)
                  : theme.colorScheme.outline,
            ),
          ),
          child: Opacity(
            opacity: enabled ? 1 : 0.45,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  link.icon,
                  size: 15,
                  color: primary && hovered ? Colors.white : accent,
                ),
                const SizedBox(width: 9),
                Text(
                  link.label,
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontSize: 13,
                    color: primary && hovered ? Colors.white : accent,
                  ),
                ),
                const SizedBox(width: 6),
                Icon(
                  Icons.arrow_outward_rounded,
                  size: 12,
                  color: primary && hovered ? Colors.white : accent,
                ),
              ],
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
