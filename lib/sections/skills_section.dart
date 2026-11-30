import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../core/utils/responsive.dart';
import '../data/models.dart';
import '../data/portfolio_data.dart';
import '../widgets/animated/hover_builder.dart';
import '../widgets/animated/reveal_on_scroll.dart';
import '../widgets/animated/skill_marquee.dart';
import '../widgets/bento_grid.dart';
import '../widgets/glass_card.dart';
import '../widgets/section_shell.dart';
import '../widgets/tag_chip.dart';

/// Technology stack, laid out as a bento grid.
///
/// Every skill sits in one continuous grid rather than a stack of per-category
/// blocks: Flutter and Dart take enlarged tiles because the whole portfolio
/// rests on them, and the rest pack in around them. Each tile still carries
/// its category, so the grouping survives without six separate headings and
/// the ragged empty cells they left behind.
class SkillsSection extends StatelessWidget {
  const SkillsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    final int columns = Responsive.value<int>(
      context,
      mobile: 2,
      tablet: 3,
      desktop: 4,
    );

    final double cellHeight = Responsive.value<double>(
      context,
      mobile: 104,
      tablet: 116,
      desktop: 124,
    );

    // A featured tile is 2×2 where there is room for it; on a two-column
    // phone layout it becomes a full-width banner instead, so it never
    // squeezes the compact tiles down to a single column.
    final bool featuredIsTall = columns >= 3;

    final List<({Skill skill, String category})> entries =
        PortfolioData.skillsWithCategory;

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
            subtitle:
                'Flutter is home turf: architecture, state management and '
                'performance, backed by Firebase, Node.js and AI tools. '
                'Always the right tool for the job.',
          ),
          const SizedBox(height: 30),
          // Two ribbons drifting against each other, like a tool rack.
          const SkillMarquee(speed: 34),
          const SizedBox(height: 8),
          const SkillMarquee(speed: 28, reverse: true, offset: 11),
          const SizedBox(height: 36),
          // On phones thirty tiles in two columns run to several screens, so
          // the same skills collapse into one compact card per category.
          if (Responsive.isMobile(context))
            const _CompactSkills()
          else
            BentoGrid(
              columns: columns,
              cellHeight: cellHeight,
              spacing: 14,
              items: _buildItems(entries, columns, featuredIsTall),
            ),
        ],
      ),
    );
  }

  /// Builds the grid's tiles and sizes the trailing one to whatever space is
  /// left in the final row.
  ///
  /// Nineteen skills do not divide evenly into any of the column counts, so
  /// without this the grid would end on a part-empty row — the exact ragged
  /// edge the bento layout exists to avoid. The leftover cells are given to a
  /// tile listing the supporting tools, which is real content rather than
  /// padding.
  static List<BentoItem> _buildItems(
    List<({Skill skill, String category})> entries,
    int columns,
    bool featuredIsTall,
  ) {
    final List<BentoItem> items = <BentoItem>[];
    int cellsUsed = 0;

    for (int i = 0; i < entries.length; i++) {
      final Skill skill = entries[i].skill;
      final bool featured = skill.isFeatured;
      final int columnSpan = featured ? 2 : 1;
      final int rowSpan = featured && featuredIsTall ? 2 : 1;

      cellsUsed += columnSpan * rowSpan;

      items.add(
        BentoItem(
          columnSpan: columnSpan,
          rowSpan: rowSpan,
          child: RevealOnScroll(
            // Cascade across the grid rather than straight down, so tiles
            // appear roughly in reading order.
            delay: Duration(milliseconds: 40 * (i % 8)),
            offsetY: 20,
            child: featured
                ? _FeaturedSkillTile(
                    skill: skill,
                    category: entries[i].category,
                    isTall: featuredIsTall,
                  )
                : _SkillTile(skill: skill, category: entries[i].category),
          ),
        ),
      );
    }

    final int remainder = (columns - (cellsUsed % columns)) % columns;
    final int fillerSpan = remainder == 0 ? columns : remainder;

    items.add(
      BentoItem(
        columnSpan: fillerSpan,
        child: RevealOnScroll(
          delay: const Duration(milliseconds: 120),
          offsetY: 20,
          child: _MoreSkillsTile(isCompact: fillerSpan == 1),
        ),
      ),
    );

    return items;
  }
}

/// Trailing tile listing supporting tools that do not each need a tile.
class _MoreSkillsTile extends StatelessWidget {
  const _MoreSkillsTile({required this.isCompact});

  /// True when only a single cell is left over, which is too narrow for the
  /// full list.
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final List<String> extras = PortfolioData.additionalSkills;

    return GlassCard(
      interactive: false,
      borderRadius: 16,
      padding: const EdgeInsets.all(14),
      child: isCompact
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(
                  Icons.more_horiz_rounded,
                  size: 22,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const Spacer(),
                Text(
                  '+${extras.length}',
                  style: theme.textTheme.titleMedium?.copyWith(fontSize: 15),
                ),
                const SizedBox(height: 3),
                Text(
                  'MORE TOOLS',
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontSize: 9,
                    letterSpacing: 0.9,
                    color: theme.colorScheme.onSurfaceVariant
                        .withValues(alpha: 0.62),
                  ),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Icon(
                      Icons.add_rounded,
                      size: 15,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 7),
                    Text(
                      'ALSO WORKING WITH',
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontSize: 9,
                        letterSpacing: 1,
                        color: theme.colorScheme.onSurfaceVariant
                            .withValues(alpha: 0.72),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                // Clipped rather than scrollable: the tile is a summary, and
                // its height is fixed by the grid.
                Expanded(
                  child: ClipRect(
                    child: Wrap(
                      spacing: 7,
                      runSpacing: 7,
                      children: extras
                          .map((String e) => TagChip(label: e, dense: true))
                          .toList(growable: false),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

/// Compact one-cell tile: icon chip, name and category.
class _SkillTile extends StatelessWidget {
  const _SkillTile({required this.skill, required this.category});

  final Skill skill;
  final String category;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return HoverBuilder(
      builder: (BuildContext context, bool hovered) {
        return GlassCard(
          accent: skill.color,
          interactive: false,
          borderRadius: 16,
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _IconChip(skill: skill, hovered: hovered, size: 34),
              const Spacer(),
              Text(
                skill.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(fontSize: 13.5),
              ),
              const SizedBox(height: 3),
              Text(
                category.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium?.copyWith(
                  fontSize: 9,
                  letterSpacing: 0.9,
                  color: theme.colorScheme.onSurfaceVariant
                      .withValues(alpha: 0.62),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Enlarged tile for a core skill. Lays out vertically when it spans two rows
/// and horizontally when it is a full-width phone banner.
class _FeaturedSkillTile extends StatelessWidget {
  const _FeaturedSkillTile({
    required this.skill,
    required this.category,
    required this.isTall,
  });

  final Skill skill;
  final String category;
  final bool isTall;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return HoverBuilder(
      builder: (BuildContext context, bool hovered) {
        return GlassCard(
          accent: skill.color,
          interactive: false,
          borderRadius: 18,
          padding: EdgeInsets.all(isTall ? 22 : 16),
          child: Stack(
            children: <Widget>[
              // Oversized watermark of the skill's own icon, bleeding off the
              // corner — the detail that makes the featured tiles read as a
              // tier above the compact ones.
              Positioned(
                right: isTall ? -26 : -18,
                bottom: isTall ? -22 : -16,
                child: Icon(
                  skill.icon,
                  size: isTall ? 132 : 84,
                  color: skill.color.withValues(alpha: hovered ? 0.20 : 0.13),
                ),
              ),
              if (isTall)
                _tallContent(theme, hovered)
              else
                _wideContent(theme, hovered),
            ],
          ),
        );
      },
    );
  }

  Widget _tallContent(ThemeData theme, bool hovered) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            _IconChip(skill: skill, hovered: hovered, size: 46),
            const Spacer(),
            _CoreBadge(color: skill.color),
          ],
        ),
        const Spacer(),
        Text(
          skill.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.headlineSmall?.copyWith(fontSize: 24),
        ),
        if (skill.note != null) ...<Widget>[
          const SizedBox(height: 6),
          Text(
            skill.note!,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(fontSize: 12.5),
          ),
        ],
        const SizedBox(height: 8),
        Text(
          category.toUpperCase(),
          style: theme.textTheme.labelMedium?.copyWith(
            fontSize: 9,
            letterSpacing: 0.9,
            color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.62),
          ),
        ),
      ],
    );
  }

  Widget _wideContent(ThemeData theme, bool hovered) {
    return Row(
      children: <Widget>[
        _IconChip(skill: skill, hovered: hovered, size: 42),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Text(
                skill.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.headlineSmall?.copyWith(fontSize: 18),
              ),
              if (skill.note != null) ...<Widget>[
                const SizedBox(height: 3),
                Text(
                  skill.note!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(fontSize: 11.5),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: 10),
        _CoreBadge(color: skill.color),
      ],
    );
  }
}

/// Rounded, tinted square holding a skill's icon.
class _IconChip extends StatelessWidget {
  const _IconChip({
    required this.skill,
    required this.hovered,
    required this.size,
  });

  final Skill skill;
  final bool hovered;
  final double size;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 240),
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.28),
        color: skill.color.withValues(alpha: hovered ? 0.26 : 0.15),
        border: Border.all(
          color: skill.color.withValues(alpha: hovered ? 0.55 : 0.28),
        ),
      ),
      child: skill.logo == null
          ? Icon(skill.icon, size: size * 0.5, color: skill.color)
          : Padding(
              padding: EdgeInsets.all(size * 0.24),
              child: SvgPicture.asset(
                skill.logo!,
                colorFilter: ColorFilter.mode(skill.color, BlendMode.srcIn),
              ),
            ),
    );
  }
}

/// Small "Core" marker on the featured tiles.
class _CoreBadge extends StatelessWidget {
  const _CoreBadge({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: color.withValues(alpha: 0.16),
        border: Border.all(color: color.withValues(alpha: 0.34)),
      ),
      child: Text(
        'CORE',
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontSize: 9,
              letterSpacing: 1.1,
              color: color,
            ),
      ),
    );
  }
}

/// Phone layout: one card per category with its skills as chips.
class _CompactSkills extends StatelessWidget {
  const _CompactSkills();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final List<SkillGroup> groups = PortfolioData.skillGroups;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (int i = 0; i < groups.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: RevealOnScroll(
              offsetX: i.isEven ? -24 : 24,
              offsetY: 0,
              child: GlassCard(
                interactive: false,
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      groups[i].title.toUpperCase(),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.primary,
                        letterSpacing: 1.3,
                        fontSize: 11.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: <Widget>[
                        for (final Skill skill in groups[i].skills)
                          TagChip(
                            label: skill.name,
                            icon: skill.icon,
                            logo: skill.logo,
                            color: skill.color,
                            filled: true,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (final String extra in PortfolioData.additionalSkills)
              TagChip(label: extra, dense: true),
          ],
        ),
      ],
    );
  }
}
