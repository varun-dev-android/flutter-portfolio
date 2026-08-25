import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/theme/theme_controller.dart';
import '../core/utils/launcher.dart';
import '../core/utils/section_navigator.dart';
import '../data/models.dart';
import '../data/portfolio_data.dart';
import 'top_nav_bar.dart';

/// Slide-in navigation used on tablet and mobile, where the horizontal link
/// row would not fit.
class MobileNavDrawer extends StatelessWidget {
  const MobileNavDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ThemeController themeController = ThemeScope.of(context);

    return Drawer(
      backgroundColor: theme.scaffoldBackgroundColor,
      width: 300,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(left: Radius.circular(24)),
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 22, 14, 10),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'AS',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: Colors.white,
                        fontFamily: 'Sora',
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          PortfolioData.name,
                          style: theme.textTheme.titleMedium
                              ?.copyWith(fontFamily: 'Sora'),
                        ),
                        Text(
                          PortfolioData.role,
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    tooltip: 'Close menu',
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ],
              ),
            ),
            const Divider(height: 24),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                children: <Widget>[
                  for (final NavItem item in PortfolioData.navItems)
                    _DrawerLink(item: item),
                ],
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: <Widget>[
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: themeController.isDark,
                    onChanged: (_) => themeController.toggle(),
                    title: Text(
                      'Dark mode',
                      style: theme.textTheme.titleMedium?.copyWith(fontSize: 15),
                    ),
                    secondary: Icon(
                      themeController.isDark
                          ? Icons.dark_mode_outlined
                          : Icons.light_mode_outlined,
                    ),
                  ),
                  const SizedBox(height: 6),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => Launcher.open(
                        context,
                        Launcher.mailTo(
                          address: PortfolioData.email,
                          subject: 'Flutter Developer opportunity',
                        ),
                      ),
                      icon: const Icon(Icons.mail_outline_rounded, size: 18),
                      label: const Text('Email me'),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerLink extends StatelessWidget {
  const _DrawerLink({required this.item});

  final NavItem item;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isActive = SectionScope.of(context).activeId == item.id;

    return ListTile(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      selected: isActive,
      selectedTileColor: theme.colorScheme.primary.withValues(alpha: 0.10),
      title: Text(
        item.label,
        style: theme.textTheme.titleMedium?.copyWith(
          fontSize: 15,
          color: isActive
              ? theme.colorScheme.primary
              : theme.colorScheme.onSurface,
        ),
      ),
      trailing: Icon(
        Icons.arrow_forward_ios_rounded,
        size: 13,
        color: isActive
            ? theme.colorScheme.primary
            : theme.colorScheme.onSurfaceVariant,
      ),
      onTap: () {
        // Close first so the scroll animation is visible behind the drawer.
        Navigator.of(context).maybePop();
        SectionScope.read(context)
            .scrollTo(item.id, navBarHeight: kNavBarHeight);
      },
    );
  }
}
