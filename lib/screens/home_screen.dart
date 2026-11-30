import 'package:flutter/material.dart';

import '../core/utils/responsive.dart';
import '../core/utils/section_navigator.dart';
import '../data/models.dart';
import '../data/portfolio_data.dart';
import '../navigation/mobile_nav_drawer.dart';
import '../navigation/top_nav_bar.dart';
import '../sections/about_section.dart';
import '../sections/contact_section.dart';
import '../sections/cta_band_section.dart';
import '../sections/education_section.dart';
import '../sections/experience_section.dart';
import '../sections/footer_section.dart';
import '../sections/hero_section.dart';
import '../sections/how_i_work_section.dart';
import '../sections/projects_section.dart';
import '../sections/services_section.dart';
import '../sections/skills_section.dart';
import '../sections/why_hire_me_section.dart';
import '../widgets/animated/hover_builder.dart';
import '../widgets/background/aurora_background.dart';
import '../widgets/background/roaming_decor.dart';

/// The single page. Every section is stacked in one scroll view and reached
/// through anchor navigation rather than routes, which is what a portfolio
/// reads best as — one continuous document.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  /// Every anchored section, in document order. Extra ids beyond the nav
  /// links still need keys so `scrollTo` can reach them.
  static const List<String> _sectionIds = <String>[
    'home',
    'about',
    'how-i-work',
    'skills',
    'experience',
    'projects',
    'services',
    'why-hire-me',
    'education',
    'contact',
    'footer',
  ];

  late final SectionNavigator _navigator = SectionNavigator(
    ids: _sectionIds,
    trackedIds:
        PortfolioData.navItems.map((NavItem item) => item.id).toList(),
  );

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void dispose() {
    _navigator.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SectionScope(
      navigator: _navigator,
      child: Scaffold(
        key: _scaffoldKey,
        endDrawer:
            Responsive.usesDrawerNav(context) ? const MobileNavDrawer() : null,
        body: AuroraBackground(
          child: Stack(
            children: <Widget>[
              // Small icons drifting behind the content.
              const Positioned.fill(child: RoamingDecor()),
              // The page itself.
              Positioned.fill(
                child: Scrollbar(
                  controller: _navigator.scrollController,
                  child: SingleChildScrollView(
                    controller: _navigator.scrollController,
                    // Physics that feel right for a long marketing page in a
                    // browser: no bounce, smooth wheel scrolling.
                    physics: const ClampingScrollPhysics(),
                    child: const Column(
                      children: <Widget>[
                        HeroSection(),
                        AboutSection(),
                        HowIWorkSection(),
                        SkillsSection(),
                        ExperienceSection(),
                        ProjectsSection(),
                        ServicesSection(),
                        WhyHireMeSection(),
                        EducationSection(),
                        CtaBandSection(),
                        ContactSection(),
                        FooterSection(),
                      ],
                    ),
                  ),
                ),
              ),
              // Fixed nav bar.
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: TopNavBar(
                  onMenuTap: () => _scaffoldKey.currentState?.openEndDrawer(),
                ),
              ),
              // Floating back-to-top control, revealed after the hero.
              const Positioned(
                right: 24,
                bottom: 24,
                child: _BackToTopButton(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Circular scroll-to-top button that fades in once the reader is past the
/// first screen.
class _BackToTopButton extends StatelessWidget {
  const _BackToTopButton();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final SectionNavigator nav = SectionScope.of(context);
    final bool visible = nav.offset > MediaQuery.sizeOf(context).height * 0.7;

    return IgnorePointer(
      ignoring: !visible,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 260),
        opacity: visible ? 1 : 0,
        child: AnimatedSlide(
          duration: const Duration(milliseconds: 260),
          offset: Offset(0, visible ? 0 : 0.4),
          child: HoverBuilder(
            onTap: () => nav.scrollTo('home'),
            builder: (BuildContext context, bool hovered) {
              return Tooltip(
                message: 'Back to top',
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: hovered
                        ? theme.colorScheme.primary
                        : theme.colorScheme.surface,
                    border: Border.all(color: theme.colorScheme.outline),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.2),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.arrow_upward_rounded,
                    size: 20,
                    color: hovered
                        ? Colors.white
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
