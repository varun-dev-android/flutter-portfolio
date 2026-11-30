import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/utils/responsive.dart';
import '../core/utils/section_navigator.dart';
import '../data/models.dart';
import '../data/portfolio_data.dart';
import '../navigation/top_nav_bar.dart';
import '../widgets/animated/hover_builder.dart';
import '../widgets/animated/reveal_on_scroll.dart';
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
      onTap: () => SectionScope.read(
        context,
      ).scrollTo('contact', navBarHeight: kNavBarHeight),
      builder: (BuildContext context, bool hovered) {
        // On hover the text area fills with the coral gradient and the copy
        // turns white, echoing the "Let's build" band.
        final Color ink = hovered ? Colors.white : theme.colorScheme.onSurface;
        final Color soft = hovered
            ? Colors.white.withValues(alpha: 0.88)
            : theme.colorScheme.onSurfaceVariant;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          transform: Matrix4.translationValues(0, hovered ? -6 : 0, 0),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: hovered
                  ? AppColors.brand.withValues(alpha: 0.5)
                  : theme.colorScheme.outline,
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: AppColors.brand.withValues(alpha: hovered ? 0.28 : 0.06),
                blurRadius: hovered ? 36 : 18,
                offset: Offset(0, hovered ? 18 : 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(23),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (service.illustration != null)
                  ColoredBox(
                    color: AppColors.brand.withValues(
                      alpha: hovered ? 0.1 : 0.05,
                    ),
                    child: AspectRatio(
                      aspectRatio: 320 / 220,
                      child: AnimatedScale(
                        duration: const Duration(milliseconds: 320),
                        curve: Curves.easeOutCubic,
                        scale: hovered ? 1.06 : 1,
                        child: FloatingIllustration(
                          asset: service.illustration!,
                          semanticLabel: service.title,
                          phase: index / 6,
                          amplitude: 4,
                        ),
                      ),
                    ),
                  ),
                Stack(
                  children: <Widget>[
                    Positioned.fill(
                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: 300),
                        opacity: hovered ? 1 : 0,
                        child: const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: <Color>[
                                AppColors.brand,
                                Color(0xFFF4573D),
                                AppColors.brandAccent,
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 22, 24, 22),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  color: hovered ? Colors.white : null,
                                  gradient: hovered
                                      ? null
                                      : AppColors.primaryGradient,
                                ),
                                child: Icon(
                                  service.icon,
                                  size: 20,
                                  color: hovered
                                      ? AppColors.brand
                                      : Colors.white,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                '0${index + 1}',
                                style: TextStyle(
                                  fontFamily: 'Sora',
                                  fontWeight: FontWeight.w700,
                                  fontSize: 30,
                                  height: 1,
                                  foreground: Paint()
                                    ..style = PaintingStyle.stroke
                                    ..strokeWidth = 1.2
                                    ..color = hovered
                                        ? Colors.white.withValues(alpha: 0.7)
                                        : AppColors.brand.withValues(
                                            alpha: 0.4,
                                          ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          AnimatedDefaultTextStyle(
                            duration: const Duration(milliseconds: 260),
                            style: theme.textTheme.titleLarge!.copyWith(
                              fontSize: 18,
                              color: ink,
                            ),
                            child: Text(service.title),
                          ),
                          const SizedBox(height: 8),
                          AnimatedDefaultTextStyle(
                            duration: const Duration(milliseconds: 260),
                            style: theme.textTheme.bodyMedium!.copyWith(
                              color: soft,
                            ),
                            child: Text(service.description),
                          ),
                          const SizedBox(height: 16),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: <Widget>[
                              for (final String item in service.deliverables)
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 260),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: hovered
                                        ? Colors.white.withValues(alpha: 0.18)
                                        : AppColors.brand.withValues(
                                            alpha: 0.07,
                                          ),
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: hovered
                                          ? Colors.white.withValues(alpha: 0.45)
                                          : AppColors.brand.withValues(
                                              alpha: 0.2,
                                            ),
                                    ),
                                  ),
                                  child: Text(
                                    item,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: hovered
                                          ? Colors.white
                                          : theme.colorScheme.primary,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          Row(
                            children: <Widget>[
                              Text(
                                'Discuss this',
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: hovered
                                      ? Colors.white
                                      : theme.colorScheme.primary,
                                ),
                              ),
                              const SizedBox(width: 6),
                              AnimatedSlide(
                                duration: const Duration(milliseconds: 260),
                                offset: Offset(hovered ? 0.4 : 0, 0),
                                child: Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 17,
                                  color: hovered
                                      ? Colors.white
                                      : theme.colorScheme.primary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
