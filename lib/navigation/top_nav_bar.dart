import 'dart:ui';

import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/theme/theme_controller.dart';
import '../core/utils/responsive.dart';
import '../core/utils/section_navigator.dart';
import '../data/models.dart';
import '../data/portfolio_data.dart';
import '../widgets/animated/hover_builder.dart';
import '../widgets/buttons.dart';

/// Height of the fixed nav bar. Sections offset their scroll target by this.
const double kNavBarHeight = 74;

/// Fixed, blurred navigation bar with anchor links, an active-section
/// indicator, a theme toggle and a reading-progress line.
class TopNavBar extends StatelessWidget {
  const TopNavBar({super.key, required this.onMenuTap});

  /// Opens the drawer on compact layouts.
  final VoidCallback onMenuTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final SectionNavigator nav = SectionScope.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final bool compact = Responsive.usesDrawerNav(context);

    // The bar is transparent over the hero and gains a background once the
    // page scrolls, so the hero reads full-bleed.
    final bool scrolled = nav.offset > 12;

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: scrolled ? 18 : 0,
          sigmaY: scrolled ? 18 : 0,
        ),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          height: kNavBarHeight,
          decoration: BoxDecoration(
            color: scrolled
                ? theme.scaffoldBackgroundColor
                    .withValues(alpha: isDark ? 0.72 : 0.78)
                : Colors.transparent,
            border: Border(
              bottom: BorderSide(
                color: scrolled
                    ? theme.colorScheme.outline.withValues(alpha: 0.6)
                    : Colors.transparent,
              ),
            ),
          ),
          child: Stack(
            children: <Widget>[
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: Responsive.gutter(context),
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1320),
                    child: Row(
                      children: <Widget>[
                        const _Wordmark(),
                        // One flexible child, not a Spacer plus a Flexible:
                        // two flex children would split the free space evenly
                        // and clip the links. Expanded takes all the room
                        // that is left and right-aligns the rail inside it,
                        // which also acts as the gap after the wordmark.
                        Expanded(
                          child: compact
                              ? const SizedBox.shrink()
                              : Align(
                                  alignment: Alignment.centerRight,
                                  child: SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    reverse: true,
                                    child: _NavLinks(activeId: nav.activeId),
                                  ),
                                ),
                        ),
                        if (!compact) const SizedBox(width: 20),
                        const _ThemeToggle(),
                        if (!compact) ...<Widget>[
                          const SizedBox(width: 14),
                          _HireMeButton(),
                        ],
                        if (compact) ...<Widget>[
                          const SizedBox(width: 10),
                          IconActionButton(
                            icon: Icons.menu_rounded,
                            tooltip: 'Open menu',
                            onPressed: onMenuTap,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              // Reading-progress line pinned to the bottom edge of the bar.
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: _ProgressLine(progress: nav.progress),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Wordmark extends StatelessWidget {
  const _Wordmark();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return HoverBuilder(
      onTap: () => SectionScope.read(context)
          .scrollTo('home', navBarHeight: kNavBarHeight),
      builder: (BuildContext context, bool hovered) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            AnimatedContainer(
              duration: const Duration(milliseconds: 240),
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(11),
                boxShadow: hovered
                    ? <BoxShadow>[
                        BoxShadow(
                          color: AppColors.flutterBlue.withValues(alpha: 0.5),
                          blurRadius: 18,
                          offset: const Offset(0, 6),
                        ),
                      ]
                    : null,
              ),
              alignment: Alignment.center,
              child: Text(
                'AS',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: Colors.white,
                  fontFamily: 'Sora',
                  fontSize: 14,
                ),
              ),
            ),
            const SizedBox(width: 12),
            // Bounded rather than flexible: the wordmark keeps its natural
            // size next to the nav rail, but its text still has a ceiling to
            // ellipsize against on narrow phones.
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 170),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    PortfolioData.name,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontFamily: 'Sora',
                      fontSize: 15,
                    ),
                  ),
                  Text(
                    PortfolioData.role,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(fontSize: 11.5),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _NavLinks extends StatelessWidget {
  const _NavLinks({required this.activeId});

  final String activeId;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: PortfolioData.navItems
          .map((NavItem item) => _NavLink(
                item: item,
                isActive: item.id == activeId,
              ))
          .toList(growable: false),
    );
  }
}

class _NavLink extends StatelessWidget {
  const _NavLink({required this.item, required this.isActive});

  final NavItem item;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return HoverBuilder(
      onTap: () => SectionScope.read(context)
          .scrollTo(item.id, navBarHeight: kNavBarHeight),
      builder: (BuildContext context, bool hovered) {
        final bool lit = hovered || isActive;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: isActive
                  ? theme.colorScheme.primary.withValues(alpha: 0.10)
                  : Colors.transparent,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  item.label,
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontSize: 14,
                    fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                    color: lit
                        ? theme.colorScheme.primary
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                // Underline indicator grows in on the active item.
                AnimatedContainer(
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeOut,
                  height: 2,
                  width: isActive ? 16 : 0,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ThemeToggle extends StatelessWidget {
  const _ThemeToggle();

  @override
  Widget build(BuildContext context) {
    final ThemeController controller = ThemeScope.of(context);

    return IconActionButton(
      icon: controller.isDark
          ? Icons.light_mode_outlined
          : Icons.dark_mode_outlined,
      tooltip: controller.isDark ? 'Switch to light mode' : 'Switch to dark mode',
      onPressed: controller.toggle,
    );
  }
}

class _HireMeButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return HoverBuilder(
      onTap: () => SectionScope.read(context)
          .scrollTo('contact', navBarHeight: kNavBarHeight),
      builder: (BuildContext context, bool hovered) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(11),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: AppColors.flutterBlue
                    .withValues(alpha: hovered ? 0.46 : 0.24),
                blurRadius: hovered ? 22 : 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Text(
            'Hire Me',
            style: theme.textTheme.labelLarge
                ?.copyWith(color: Colors.white, fontSize: 14),
          ),
        );
      },
    );
  }
}

/// Thin gradient line showing how far down the page the reader is.
class _ProgressLine extends StatelessWidget {
  const _ProgressLine({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 2,
      child: Align(
        alignment: Alignment.centerLeft,
        child: FractionallySizedBox(
          widthFactor: progress.clamp(0.0, 1.0),
          child: const DecoratedBox(
            decoration: BoxDecoration(gradient: AppColors.headlineGradient),
          ),
        ),
      ),
    );
  }
}
