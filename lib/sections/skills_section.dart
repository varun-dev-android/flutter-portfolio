import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../core/constants/app_colors.dart';
import '../data/models.dart';
import '../data/portfolio_data.dart';
import '../widgets/animated/hover_builder.dart';
import '../widgets/animated/reveal_on_scroll.dart';
import '../widgets/animated/skill_marquee.dart';
import '../widgets/section_shell.dart';
import '../widgets/tag_chip.dart';

/// "My tech arsenal": two skill ribbons drifting against each other, then
/// category tabs over a grid of logo tiles that pop in whenever the
/// category changes.
class SkillsSection extends StatelessWidget {
  const SkillsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return SectionShell(
      id: 'skills',
      background: theme.colorScheme.surfaceContainerHighest
          .withValues(alpha: theme.brightness == Brightness.dark ? 0.35 : 0.5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const SectionHeader(
            eyebrow: 'Skills & technologies',
            title: 'My tech arsenal',
            accent: 'arsenal',
            alignment: CrossAxisAlignment.center,
            subtitle: 'Flutter is home turf: architecture, state management and '
                'performance, backed by Firebase, Node.js and AI tools. '
                'Always the right tool for the job.',
          ),
          const SizedBox(height: 30),
          const SkillMarquee(speed: 34),
          const SizedBox(height: 8),
          const SkillMarquee(speed: 28, reverse: true, offset: 11),
          const SizedBox(height: 36),
          const RevealOnScroll(child: _SkillTabs()),
          const SizedBox(height: 26),
          RevealOnScroll(
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final String extra in PortfolioData.additionalSkills)
                  TagChip(label: extra, dense: true),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SkillTabs extends StatefulWidget {
  const _SkillTabs();

  @override
  State<_SkillTabs> createState() => _SkillTabsState();
}

class _SkillTabsState extends State<_SkillTabs> {
  static const String _all = 'All';

  String _tab = _all;

  List<({Skill skill, String category})> get _visible {
    final List<({Skill skill, String category})> all =
        PortfolioData.skillsWithCategory;
    if (_tab == _all) return all;
    return all
        .where((({Skill skill, String category}) e) => e.category == _tab)
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final List<String> tabs = <String>[
      _all,
      ...PortfolioData.skillGroups.map((SkillGroup g) => g.title),
    ];
    final List<({Skill skill, String category})> items = _visible;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (final String t in tabs)
              _TabPill(
                label: t,
                count: t == _all
                    ? PortfolioData.allSkills.length
                    : PortfolioData.skillGroups
                        .firstWhere((SkillGroup g) => g.title == t)
                        .skills
                        .length,
                selected: t == _tab,
                onTap: () => setState(() => _tab = t),
              ),
          ],
        ),
        const SizedBox(height: 24),
        AnimatedSize(
          duration: const Duration(milliseconds: 360),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints c) {
              const double gap = 12;
              final int columns = (c.maxWidth / 170).floor().clamp(3, 6);
              final double width = (c.maxWidth - gap * (columns - 1)) / columns;

              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: <Widget>[
                  for (int i = 0; i < items.length; i++)
                    SizedBox(
                      // Keyed by tab, so switching category replays the pop-in.
                      key: ValueKey<String>('$_tab-${items[i].skill.name}'),
                      width: width,
                      child: _PopIn(
                        index: i,
                        child: _LogoTile(
                          skill: items[i].skill,
                          category: items[i].category,
                          compact: width < 150,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _TabPill extends StatelessWidget {
  const _TabPill({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return HoverBuilder(
      onTap: onTap,
      builder: (BuildContext context, bool hovered) => AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.fromLTRB(14, 9, 10, 9),
        decoration: BoxDecoration(
          gradient: selected ? AppColors.primaryGradient : null,
          color: selected
              ? null
              : (hovered
                  ? AppColors.brand.withValues(alpha: 0.08)
                  : theme.colorScheme.surface),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected
                ? Colors.transparent
                : AppColors.brand.withValues(alpha: hovered ? 0.4 : 0.18),
          ),
          boxShadow: selected
              ? <BoxShadow>[
                  BoxShadow(
                    color: AppColors.brand.withValues(alpha: 0.3),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontSize: 13,
                  color: selected ? Colors.white : theme.colorScheme.onSurface,
                ),
              ),
            ),
            const SizedBox(width: 7),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: selected
                    ? Colors.white.withValues(alpha: 0.25)
                    : AppColors.brand.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '$count',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontSize: 11,
                  color: selected ? Colors.white : theme.colorScheme.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Scales and fades a tile in, staggered by its position in the grid.
/// A TweenAnimationBuilder rather than timers: nothing is left pending if the
/// tab changes mid-animation.
class _PopIn extends StatelessWidget {
  const _PopIn({required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final int delay = (index * 35).clamp(0, 700);
    final int total = 380 + delay;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: total),
      curve: Interval(delay / total, 1, curve: Curves.easeOutBack),
      child: child,
      builder: (BuildContext context, double t, Widget? child) => Opacity(
        opacity: t.clamp(0.0, 1.0),
        child: Transform.scale(scale: 0.85 + 0.15 * t, child: child),
      ),
    );
  }
}

class _LogoTile extends StatelessWidget {
  const _LogoTile({
    required this.skill,
    required this.category,
    required this.compact,
  });

  final Skill skill;
  final String category;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final double mark = compact ? 40 : 50;

    return HoverBuilder(
      cursor: SystemMouseCursors.basic,
      builder: (BuildContext context, bool hovered) => AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
        height: compact ? 124 : 148,
        transform: Matrix4.translationValues(0, hovered ? -5 : 0, 0),
        padding: EdgeInsets.all(compact ? 10 : 14),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: hovered
                ? skill.color.withValues(alpha: 0.55)
                : theme.colorScheme.outline,
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: skill.color.withValues(alpha: hovered ? 0.25 : 0.06),
              blurRadius: hovered ? 24 : 12,
              offset: Offset(0, hovered ? 12 : 5),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            AnimatedContainer(
              duration: const Duration(milliseconds: 240),
              width: mark,
              height: mark,
              padding: EdgeInsets.all(mark * 0.24),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: skill.color.withValues(alpha: hovered ? 0.2 : 0.11),
              ),
              child: skill.logo != null
                  ? SvgPicture.asset(
                      skill.logo!,
                      colorFilter:
                          ColorFilter.mode(skill.color, BlendMode.srcIn),
                    )
                  : FittedBox(child: Icon(skill.icon, color: skill.color)),
            ),
            SizedBox(height: compact ? 8 : 10),
            // Flexible, so a long two-line name gives way instead of
            // pushing the tile past its fixed height.
            Flexible(
              child: Text(
                skill.name,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontSize: compact ? 12.5 : 14,
                  height: 1.2,
                ),
              ),
            ),
            if (!compact) ...<Widget>[
              const SizedBox(height: 3),
              Text(
                category,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
