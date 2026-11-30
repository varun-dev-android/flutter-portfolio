import 'package:flutter/material.dart';

import '../widgets/animated/scroll_linked.dart';
import '../core/constants/app_colors.dart';
import '../core/utils/launcher.dart';
import '../core/utils/responsive.dart';
import '../core/utils/section_navigator.dart';
import '../data/models.dart';
import '../data/portfolio_data.dart';
import '../navigation/top_nav_bar.dart';
import '../widgets/animated/hover_builder.dart';
import '../widgets/buttons.dart';

/// Closing band: identity, quick links, contact shortcuts and a back-to-top
/// control.
class FooterSection extends StatelessWidget {
  const FooterSection({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool compact = Responsive.isCompact(context);
    final double gutter = Responsive.gutter(context);

    return Container(
      key: SectionScope.read(context).keyFor('footer'),
      width: double.infinity,
      decoration: BoxDecoration(
        color: theme.brightness == Brightness.dark
            ? const Color(0xFF0F0709)
            : AppColors.espresso,
        border: Border(top: BorderSide(color: theme.colorScheme.outline)),
      ),
      padding: EdgeInsets.fromLTRB(gutter, 56, gutter, 28),
      child: Center(
        child: ConstrainedBox(
          constraints:
              const BoxConstraints(maxWidth: Responsive.maxContentWidth),
          child: Column(
            children: <Widget>[
              if (compact)
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    _FooterIdentity(),
                    SizedBox(height: 34),
                    _FooterLinks(),
                    SizedBox(height: 30),
                    _FooterContact(),
                  ],
                )
              else
                const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(flex: 5, child: _FooterIdentity()),
                    Expanded(flex: 3, child: _FooterLinks()),
                    Expanded(flex: 4, child: _FooterContact()),
                  ],
                ),
              const SizedBox(height: 36),
              const _GiantName(),
              const SizedBox(height: 18),
              Divider(color: Colors.white.withValues(alpha: 0.12)),
              const SizedBox(height: 20),
              _FooterBottomBar(compact: compact),
            ],
          ),
        ),
      ),
    );
  }
}

/// The name set huge and faded across the footer, as a signature.
class _GiantName extends StatelessWidget {
  const _GiantName();

  @override
  Widget build(BuildContext context) {
    return ScrollLinked(
      builder: (BuildContext context, double t, Widget? _) {
        // Spread wide while the name is low on screen, gathered by the time
        // the page bottoms out (where t settles around 0.3).
        final double spread = ((t - 0.32) / 0.45).clamp(0.0, 1.0);
        return Opacity(
          opacity: 1 - spread * 0.6,
          child: _name(letterSpacing: -4 + spread * 46),
        );
      },
    );
  }

  Widget _name({required double letterSpacing}) {
    return SizedBox(
        width: double.infinity,
        child: FittedBox(
          fit: BoxFit.fitWidth,
          child: ShaderMask(
            blendMode: BlendMode.srcIn,
            shaderCallback: (Rect bounds) => LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[
                Colors.white.withValues(alpha: 0.22),
                Colors.white.withValues(alpha: 0.03),
              ],
            ).createShader(bounds),
            child: Text(
              PortfolioData.name.toUpperCase(),
              maxLines: 1,
              style: TextStyle(
                fontFamily: 'Sora',
                fontWeight: FontWeight.w700,
                fontSize: 120,
                height: 1,
                letterSpacing: letterSpacing,
                color: Colors.white,
              ),
            ),
          ),
        ),
    );
  }
}

class _FooterIdentity extends StatelessWidget {
  const _FooterIdentity();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: const Text(
                'AS',
                style: TextStyle(
                  fontFamily: 'Sora',
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  fontSize: 15,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  PortfolioData.name,
                  style: const TextStyle(
                    fontFamily: 'Sora',
                    fontWeight: FontWeight.w600,
                    fontSize: 17,
                    color: Colors.white,
                  ),
                ),
                Text(
                  PortfolioData.role,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.white.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 20),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 340),
          child: Text(
            'Building scalable, beautiful cross-platform mobile applications '
            'with Flutter. Currently open to new opportunities.',
            style: TextStyle(
              fontSize: 14,
              height: 1.7,
              color: Colors.white.withValues(alpha: 0.62),
            ),
          ),
        ),
        const SizedBox(height: 22),
        const _SocialRow(),
      ],
    );
  }
}

class _SocialRow extends StatelessWidget {
  const _SocialRow();

  @override
  Widget build(BuildContext context) {
    // Only render buttons whose destination has actually been configured.
    final List<(IconData, String, String)> links = <(IconData, String, String)>[
      (Icons.mail_outline_rounded, 'Email', 'mailto:${PortfolioData.email}'),
      (Icons.phone_outlined, 'Phone', 'tel:${PortfolioData.phoneDialable}'),
      if (PortfolioData.linkedInUrl.isNotEmpty)
        (Icons.business_center_outlined, 'LinkedIn', PortfolioData.linkedInUrl),
      if (PortfolioData.githubUrl.isNotEmpty)
        (Icons.code_rounded, 'GitHub', PortfolioData.githubUrl),
    ];

    return Row(
      children: links
          .map(((IconData, String, String) link) => Padding(
                padding: const EdgeInsets.only(right: 10),
                child: HoverBuilder(
                  onTap: () => Launcher.open(context, link.$3),
                  builder: (BuildContext context, bool hovered) {
                    return Tooltip(
                      message: link.$2,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(11),
                          color: Colors.white
                              .withValues(alpha: hovered ? 0.16 : 0.07),
                          border: Border.all(
                            color: Colors.white
                                .withValues(alpha: hovered ? 0.4 : 0.14),
                          ),
                        ),
                        child: Icon(
                          link.$1,
                          size: 18,
                          color: Colors.white
                              .withValues(alpha: hovered ? 1 : 0.72),
                        ),
                      ),
                    );
                  },
                ),
              ))
          .toList(growable: false),
    );
  }
}

class _FooterLinks extends StatelessWidget {
  const _FooterLinks();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const _FooterHeading(text: 'Explore'),
        const SizedBox(height: 16),
        for (final NavItem item in PortfolioData.navItems)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: HoverBuilder(
              onTap: () => SectionScope.read(context)
                  .scrollTo(item.id, navBarHeight: kNavBarHeight),
              builder: (BuildContext context, bool hovered) {
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: hovered ? 14 : 0,
                      height: 1,
                      margin: EdgeInsets.only(right: hovered ? 8 : 0),
                      color: AppColors.brandAccent,
                    ),
                    Text(
                      item.label,
                      style: TextStyle(
                        fontSize: 14,
                        color: hovered
                            ? Colors.white
                            : Colors.white.withValues(alpha: 0.62),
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

class _FooterContact extends StatelessWidget {
  const _FooterContact();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const _FooterHeading(text: 'Get in touch'),
        const SizedBox(height: 16),
        _FooterContactRow(
          icon: Icons.alternate_email_rounded,
          text: PortfolioData.email,
          url: 'mailto:${PortfolioData.email}',
        ),
        _FooterContactRow(
          icon: Icons.phone_outlined,
          text: PortfolioData.phone,
          url: 'tel:${PortfolioData.phoneDialable}',
        ),
        const _FooterContactRow(
          icon: Icons.place_outlined,
          text: PortfolioData.location,
        ),
        const SizedBox(height: 18),
        PrimaryButton(
          label: 'Hire Me',
          icon: Icons.handshake_outlined,
          onPressed: () => SectionScope.read(context)
              .scrollTo('contact', navBarHeight: kNavBarHeight),
        ),
      ],
    );
  }
}

class _FooterHeading extends StatelessWidget {
  const _FooterHeading({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: TextStyle(
        fontFamily: 'Inter',
        fontSize: 11.5,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.4,
        color: Colors.white.withValues(alpha: 0.45),
      ),
    );
  }
}

class _FooterContactRow extends StatelessWidget {
  const _FooterContactRow({required this.icon, required this.text, this.url});

  final IconData icon;
  final String text;
  final String? url;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: HoverBuilder(
        enabled: url != null,
        onTap: url == null ? null : () => Launcher.open(context, url),
        builder: (BuildContext context, bool hovered) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(
                icon,
                size: 16,
                color: Colors.white.withValues(alpha: hovered ? 0.9 : 0.5),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  text,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white
                        .withValues(alpha: hovered ? 1 : 0.68),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _FooterBottomBar extends StatelessWidget {
  const _FooterBottomBar({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final TextStyle style = TextStyle(
      fontSize: 12.5,
      color: Colors.white.withValues(alpha: 0.5),
    );

    final Widget copyright = Text(
      '© ${DateTime.now().year} ${PortfolioData.name}. All rights reserved.',
      style: style,
    );

    final Widget builtWith = Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(
          Icons.flutter_dash,
          size: 15,
          color: AppColors.brandAccent.withValues(alpha: 0.8),
        ),
        const SizedBox(width: 8),
        // Flexible so the note wraps on narrow footers rather than pushing
        // the row past the edge.
        Flexible(child: Text(PortfolioData.footerNote, style: style)),
      ],
    );

    final Widget backToTop = HoverBuilder(
      onTap: () => SectionScope.read(context).scrollTo('home'),
      builder: (BuildContext context, bool hovered) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              'Back to top',
              style: style.copyWith(
                color: Colors.white.withValues(alpha: hovered ? 0.95 : 0.5),
              ),
            ),
            const SizedBox(width: 8),
            AnimatedSlide(
              duration: const Duration(milliseconds: 220),
              offset: Offset(0, hovered ? -0.2 : 0),
              child: Icon(
                Icons.arrow_upward_rounded,
                size: 15,
                color: Colors.white.withValues(alpha: hovered ? 0.95 : 0.5),
              ),
            ),
          ],
        );
      },
    );

    if (compact) {
      return Column(
        children: <Widget>[
          builtWith,
          const SizedBox(height: 12),
          copyright,
          const SizedBox(height: 14),
          backToTop,
        ],
      );
    }

    // Wrap rather than Row: the three items sit on one line when there is
    // room and reflow onto a second line when there is not, instead of
    // overflowing at awkward in-between widths.
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 28,
      runSpacing: 14,
      children: <Widget>[
        copyright,
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 28,
          runSpacing: 12,
          children: <Widget>[builtWith, backToTop],
        ),
      ],
    );
  }
}
