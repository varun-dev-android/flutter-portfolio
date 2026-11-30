import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../core/constants/app_colors.dart';
import '../core/utils/launcher.dart';
import '../core/utils/responsive.dart';
import '../data/models.dart';
import '../data/portfolio_data.dart';
import '../widgets/animated/animated_counter.dart';
import '../widgets/animated/hover_builder.dart';
import '../widgets/animated/reveal_on_scroll.dart';
import '../widgets/animated/scroll_linked.dart';
import '../widgets/section_shell.dart';
import '../widgets/show_more.dart';

/// Professional experience as a large job card: a coral header with the
/// role, company and a live "Current" badge, headline numbers, highlights as
/// icon tiles, and the domains and stack the work covered.
class ExperienceSection extends StatelessWidget {
  const ExperienceSection({super.key});

  @override
  Widget build(BuildContext context) {
    return SectionShell(
      id: 'experience',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const SectionHeader(
            eyebrow: 'Experience',
            title: 'Where I have been building',
            accent: 'building',
            subtitle: 'Production Flutter work across astrology platforms, '
                'e-commerce app builders and quick-commerce delivery.',
          ),
          const SizedBox(height: 44),
          for (final ExperienceItem item in PortfolioData.experience)
            Padding(
              padding: const EdgeInsets.only(bottom: 28),
              child: RevealOnScroll(
                scaleFrom: 0.95,
                offsetY: 36,
                duration: const Duration(milliseconds: 760),
                child: _JobCard(item: item),
              ),
            ),
        ],
      ),
    );
  }
}

class _JobCard extends StatelessWidget {
  const _JobCard({required this.item});

  final ExperienceItem item;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool mobile = Responsive.isMobile(context);

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: theme.colorScheme.outline),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.brand.withValues(alpha: 0.10),
            blurRadius: 40,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(29),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _Header(item: item),
            Padding(
              padding: EdgeInsets.all(mobile ? 20 : 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const _Numbers(),
                  const SizedBox(height: 26),
                  _Label('What I did'),
                  const SizedBox(height: 14),
                  _Highlights(item: item),
                  const SizedBox(height: 24),
                  if (mobile) ...<Widget>[
                    _Label('Domains'),
                    const SizedBox(height: 10),
                    const _Domains(),
                    const SizedBox(height: 20),
                    _Label('Stack'),
                    const SizedBox(height: 10),
                    const _Stack(),
                  ] else
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              _Label('Domains'),
                              const SizedBox(height: 10),
                              const _Domains(),
                            ],
                          ),
                        ),
                        const SizedBox(width: 28),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              _Label('Stack'),
                              const SizedBox(height: 10),
                              const _Stack(),
                            ],
                          ),
                        ),
                      ],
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

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Text(
      text.toUpperCase(),
      style: theme.textTheme.labelMedium?.copyWith(
        color: theme.colorScheme.primary,
        letterSpacing: 1.4,
        fontSize: 11.5,
      ),
    );
  }
}

/// Coral header: company mark, role, company, period and a pulsing badge.
class _Header extends StatelessWidget {
  const _Header({required this.item});

  final ExperienceItem item;

  @override
  Widget build(BuildContext context) {
    final bool mobile = Responsive.isMobile(context);

    return ScrollLinked(
      builder: (BuildContext context, double t, Widget? child) {
        final double swing = t.clamp(-1.0, 1.0);
        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment(-1 + swing * 0.8, -1),
              end: Alignment(1 - swing * 0.8, 1),
              colors: const <Color>[
                AppColors.brand,
                Color(0xFFF4573D),
                AppColors.brandAccent,
              ],
            ),
          ),
          child: child,
        );
      },
      child: Stack(
        children: <Widget>[
          Positioned(
            right: -50,
            top: -60,
            width: 220,
            height: 220,
            child: IgnorePointer(
              child: SvgPicture.asset(
                'assets/decor/rings.svg',
                colorFilter: ColorFilter.mode(
                  Colors.white.withValues(alpha: 0.18),
                  BlendMode.srcIn,
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              mobile ? 20 : 30,
              mobile ? 22 : 30,
              mobile ? 20 : 30,
              mobile ? 22 : 28,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Container(
                      width: mobile ? 48 : 58,
                      height: mobile ? 48 : 58,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.15),
                            blurRadius: 16,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.apartment_rounded,
                        color: AppColors.brand,
                        size: mobile ? 24 : 28,
                      ),
                    ),
                    const Spacer(),
                    if (item.isCurrent) const _CurrentBadge(),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  item.role,
                  style: TextStyle(
                    fontFamily: 'Sora',
                    fontWeight: FontWeight.w700,
                    fontSize: mobile ? 26 : 34,
                    height: 1.1,
                    letterSpacing: -0.6,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                HoverBuilder(
                  enabled: item.hasCompanyUrl,
                  onTap: item.hasCompanyUrl
                      ? () => Launcher.open(context, item.companyUrl)
                      : null,
                  builder: (BuildContext context, bool hovered) => Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Flexible(
                        child: Text(
                          item.company,
                          style: TextStyle(
                            fontFamily: 'InstrumentSerif',
                            fontStyle: FontStyle.italic,
                            fontSize: mobile ? 21 : 25,
                            color: Colors.white,
                            decoration: hovered
                                ? TextDecoration.underline
                                : TextDecoration.none,
                            decorationColor: Colors.white,
                          ),
                        ),
                      ),
                      if (item.hasCompanyUrl) ...<Widget>[
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.arrow_outward_rounded,
                          size: 16,
                          color: Colors.white,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 18,
                  runSpacing: 8,
                  children: <Widget>[
                    _Meta(icon: Icons.calendar_today_outlined, text: item.period),
                    _Meta(icon: Icons.place_outlined, text: item.location),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 15, color: Colors.white.withValues(alpha: 0.85)),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            text,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
              color: Colors.white.withValues(alpha: 0.9),
            ),
          ),
        ),
      ],
    );
  }
}

class _CurrentBadge extends StatefulWidget {
  const _CurrentBadge();

  @override
  State<_CurrentBadge> createState() => _CurrentBadgeState();
}

class _CurrentBadgeState extends State<_CurrentBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          FadeTransition(
            opacity: Tween<double>(begin: 0.4, end: 1).animate(_pulse),
            child: Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.accentMint,
              ),
            ),
          ),
          const SizedBox(width: 7),
          const Text(
            'Current role',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

/// Three headline numbers that count up on view.
class _Numbers extends StatelessWidget {
  const _Numbers();

  @override
  Widget build(BuildContext context) {
    final bool mobile = Responsive.isMobile(context);
    final List<(int, String, String)> stats = <(int, String, String)>[
      (PortfolioData.playStoreAppCount, '', 'apps shipped to Google Play'),
      (100, 'K+', 'users across shipped apps'),
      (40, '%', 'faster load times'),
    ];

    Widget tile((int, String, String) s) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          decoration: BoxDecoration(
            color: AppColors.brand.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.brand.withValues(alpha: 0.16)),
          ),
          // Number above its label, so narrow tiles never squeeze them.
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ShaderMask(
                blendMode: BlendMode.srcIn,
                shaderCallback: (Rect b) =>
                    AppColors.primaryGradient.createShader(b),
                child: AnimatedCounter(
                  value: s.$1,
                  suffix: s.$2,
                  style: TextStyle(
                    fontFamily: 'Sora',
                    fontWeight: FontWeight.w700,
                    fontSize: mobile ? 26 : 30,
                    height: 1,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                s.$3,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ],
          ),
        );

    if (mobile) {
      return Column(
        children: <Widget>[
          for (final (int, String, String) s in stats) ...<Widget>[
            tile(s),
            const SizedBox(height: 10),
          ],
        ],
      );
    }
    return Row(
      children: <Widget>[
        for (int i = 0; i < stats.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(width: 14),
          Expanded(child: tile(stats[i])),
        ],
      ],
    );
  }
}

/// Picks an icon that matches what a highlight is about.
IconData _iconFor(String text) {
  final String t = text.toLowerCase();
  if (t.contains('client')) return Icons.forum_outlined;
  if (t.contains('ai tools')) return Icons.auto_awesome_outlined;
  if (t.contains('payment')) return Icons.payments_outlined;
  if (t.contains('maps') || t.contains('location')) return Icons.map_outlined;
  if (t.contains('e-commerce') || t.contains('shopify')) {
    return Icons.storefront_outlined;
  }
  if (t.contains('performance') || t.contains('load times')) {
    return Icons.speed_rounded;
  }
  if (t.contains('play store') || t.contains('deployments')) {
    return Icons.rocket_launch_outlined;
  }
  if (t.contains('firebase')) return Icons.cloud_outlined;
  if (t.contains('astro') || t.contains('kundli')) {
    return Icons.auto_awesome_mosaic_outlined;
  }
  return Icons.check_circle_outline_rounded;
}

class _Highlights extends StatelessWidget {
  const _Highlights({required this.item});

  final ExperienceItem item;

  @override
  Widget build(BuildContext context) {
    final bool mobile = Responsive.isMobile(context);
    final List<Widget> tiles = <Widget>[
      for (int i = 0; i < item.highlights.length; i++)
        RevealOnScroll(
          delay: Duration(milliseconds: 50 * (i % 4)),
          offsetY: 18,
          child: _HighlightTile(text: item.highlights[i]),
        ),
    ];

    if (mobile) {
      return ShowMoreColumn(
        visibleCount: 4,
        moreLabel: 'Show all highlights',
        children: <Widget>[
          for (final Widget t in tiles)
            Padding(padding: const EdgeInsets.only(bottom: 10), child: t),
        ],
      );
    }
    return ResponsiveWrapGrid(
      columns: 2,
      spacing: 12,
      runSpacing: 12,
      children: tiles,
    );
  }
}

class _HighlightTile extends StatelessWidget {
  const _HighlightTile({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return HoverBuilder(
      cursor: SystemMouseCursors.basic,
      builder: (BuildContext context, bool hovered) => AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: hovered
              ? AppColors.brand.withValues(alpha: 0.06)
              : theme.colorScheme.surfaceContainerHighest
                  .withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: hovered
                ? AppColors.brand.withValues(alpha: 0.35)
                : Colors.transparent,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                gradient: hovered ? AppColors.primaryGradient : null,
                color: hovered ? null : AppColors.brand.withValues(alpha: 0.12),
              ),
              child: Icon(
                _iconFor(text),
                size: 17,
                color: hovered ? Colors.white : AppColors.brand,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: 14,
                  height: 1.55,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.85),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Domains extends StatelessWidget {
  const _Domains();

  static const List<(String, IconData)> _domains = <(String, IconData)>[
    ('Astrology platforms', Icons.auto_awesome_outlined),
    ('E-commerce app builders', Icons.storefront_outlined),
    ('Quick-commerce & delivery', Icons.delivery_dining_outlined),
    ('Workforce HRM', Icons.badge_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: <Widget>[
        for (final (String, IconData) d in _domains)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: AppColors.brand.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: AppColors.brand.withValues(alpha: 0.22)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(d.$2, size: 14, color: theme.colorScheme.primary),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    d.$1,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Stack extends StatelessWidget {
  const _Stack();

  static const List<(String, String)> _stack = <(String, String)>[
    ('Flutter', 'flutter'),
    ('Dart', 'dart'),
    ('Firebase', 'firebase'),
    ('Node.js', 'nodedotjs'),
    ('GraphQL', 'graphql'),
    ('Google Maps', 'googlemaps'),
    ('Shopify', 'shopify'),
    ('WooCommerce', 'woocommerce'),
  ];

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: <Widget>[
        for (final (String, String) s in _stack)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: theme.colorScheme.outline),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                SvgPicture.asset(
                  'assets/logos/${s.$2}.svg',
                  width: 14,
                  height: 14,
                  colorFilter: const ColorFilter.mode(
                    AppColors.brand,
                    BlendMode.srcIn,
                  ),
                ),
                const SizedBox(width: 7),
                Text(
                  s.$1,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
