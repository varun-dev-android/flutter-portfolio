import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/constants/app_colors.dart';
import '../../core/services/resume_service.dart';
import '../../core/utils/launcher.dart';
import '../../data/models.dart';
import '../../data/portfolio_data.dart';

/// Fixed design-space geometry of the demo phone. The whole device is laid
/// out at this size and scaled by its parent, so nothing inside needs to be
/// responsive.
class PhoneMetrics {
  const PhoneMetrics._();

  static const double deviceWidth = 320;
  static const double deviceHeight = 660;
  static const double bezel = 11;
  static const double cornerRadius = 50;

  static const double deviceAspect = deviceHeight / deviceWidth;

  static const double screenWidth = deviceWidth - bezel * 2;
  static const double screenHeight = deviceHeight - bezel * 2;
}

/// The four tabs of the demo app, in bottom-bar order.
enum PhoneTab {
  home('Home', Icons.home_rounded),
  apps('Apps', Icons.apps_rounded),
  resume('Resume', Icons.description_outlined),
  chat('Chat', Icons.chat_bubble_outline_rounded);

  const PhoneTab(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// Shorthand for the phone's type scale.
TextStyle _t(
  double size, {
  FontWeight weight = FontWeight.w400,
  Color? color,
  double height = 1.35,
  bool display = false,
}) =>
    TextStyle(
      fontFamily: display ? 'Sora' : 'Inter',
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
    );

/// Wraps a screen so content that is a few pixels too tall is clipped rather
/// than reported as an overflow. The physics deliberately refuse user
/// scrolling: a vertical swipe or wheel over the phone then reaches the page.
Widget _fixed(Widget child) => SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: child,
    );

/// AnimatedSwitcher layout that pins children to the top instead of
/// centring them, so screens of different heights do not jump around.
Widget _topLayout(Widget? current, List<Widget> previous) => Stack(
      alignment: Alignment.topCenter,
      children: <Widget>[...previous, ?current],
    );

/// The app running inside the phone.
class PhoneApp extends StatelessWidget {
  const PhoneApp({
    super.key,
    required this.tab,
    required this.touring,
    required this.onTabSelected,
  });

  final int tab;

  /// True while the phone is touring itself; screens use it to animate
  /// their own content so the tour shows more than static tabs.
  final bool touring;

  final ValueChanged<int> onTabSelected;

  @override
  Widget build(BuildContext context) {
    final Brightness brightness = Theme.of(context).brightness;
    final bool isDark = brightness == Brightness.dark;

    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: AppColors.brand,
      brightness: brightness,
    ).copyWith(
      primary: isDark ? AppColors.brandLight : AppColors.brand,
      surface: isDark ? const Color(0xFF0C1220) : const Color(0xFFF5F7FB),
      surfaceContainerHighest:
          isDark ? const Color(0xFF172036) : const Color(0xFFE7ECF5),
      surfaceContainer: isDark ? const Color(0xFF121A2B) : Colors.white,
    );

    final ThemeData theme = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: 'Inter',
      splashFactory: InkRipple.splashFactory,
    );

    final MediaQueryData media = MediaQuery.of(context).copyWith(
      size: const Size(PhoneMetrics.screenWidth, PhoneMetrics.screenHeight),
      padding: EdgeInsets.zero,
      viewPadding: EdgeInsets.zero,
      viewInsets: EdgeInsets.zero,
      textScaler: TextScaler.noScaling,
    );

    final PhoneTab current = PhoneTab.values[tab];

    return MediaQuery(
      data: media,
      child: Theme(
        data: theme,
        child: Material(
          color: scheme.surface,
          child: DefaultTextStyle(
            style: _t(12, color: scheme.onSurface),
            child: Column(
              children: <Widget>[
                const _StatusBar(),
                Expanded(
                  child: ClipRect(
                    child: AnimatedSwitcher(
                      // Fade-through: the old screen fades out in the first
                      // half, the new one fades in during the second, so two
                      // screens never overlap mid-transition.
                      duration: const Duration(milliseconds: 460),
                      switchInCurve:
                          const Interval(0.45, 1, curve: Curves.easeOutCubic),
                      switchOutCurve:
                          const Interval(0.55, 1, curve: Curves.easeInCubic),
                      layoutBuilder: _topLayout,
                      transitionBuilder:
                          (Widget child, Animation<double> animation) {
                        return FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0.06, 0),
                              end: Offset.zero,
                            ).animate(animation),
                            child: child,
                          ),
                        );
                      },
                      child: KeyedSubtree(
                        key: ValueKey<PhoneTab>(current),
                        child: switch (current) {
                          PhoneTab.home => _HomeScreen(onNavigate: onTabSelected),
                          PhoneTab.apps => _AppsTab(autoplay: touring),
                          PhoneTab.resume => _ResumeScreen(autoplay: touring),
                          PhoneTab.chat => const _ChatScreen(),
                        },
                      ),
                    ),
                  ),
                ),
                _BottomNav(selected: tab, onSelected: onTabSelected),
                const _HomeIndicator(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ===========================================================================
// Chrome: status bar, bottom navigation, home indicator
// ===========================================================================

class _StatusBar extends StatelessWidget {
  const _StatusBar();

  @override
  Widget build(BuildContext context) {
    final Color ink = Theme.of(context).colorScheme.onSurface;
    final DateTime now = DateTime.now();
    final String time =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    return Container(
      height: 42,
      padding: const EdgeInsets.fromLTRB(30, 12, 24, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(time, style: _t(13, weight: FontWeight.w600, color: ink)),
          const Spacer(),
          Icon(Icons.signal_cellular_alt_rounded, size: 15, color: ink),
          const SizedBox(width: 4),
          Icon(Icons.wifi_rounded, size: 15, color: ink),
          const SizedBox(width: 5),
          // Drawn battery: an outline with a fill, plus the terminal nub.
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Row(
              children: <Widget>[
                Container(
                  width: 22,
                  height: 11,
                  padding: const EdgeInsets.all(1.5),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(3.5),
                    border: Border.all(color: ink.withValues(alpha: 0.5)),
                  ),
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: 0.8,
                    child: Container(
                      decoration: BoxDecoration(
                        color: ink,
                        borderRadius: BorderRadius.circular(1.5),
                      ),
                    ),
                  ),
                ),
                Container(
                  width: 1.6,
                  height: 4,
                  margin: const EdgeInsets.only(left: 1),
                  color: ink.withValues(alpha: 0.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  const _BottomNav({required this.selected, required this.onSelected});

  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Container(
      height: 60,
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        border: Border(
          top: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.4)),
        ),
      ),
      child: Row(
        children: <Widget>[
          for (final PhoneTab tab in PhoneTab.values)
            Expanded(
              child: InkWell(
                onTap: () => onSelected(tab.index),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 260),
                      curve: Curves.easeOutCubic,
                      width: tab.index == selected ? 54 : 34,
                      height: 28,
                      decoration: BoxDecoration(
                        color: tab.index == selected
                            ? scheme.primary.withValues(alpha: 0.16)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        tab.icon,
                        size: 19,
                        color: tab.index == selected
                            ? scheme.primary
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      tab.label,
                      style: _t(
                        10.5,
                        weight: tab.index == selected
                            ? FontWeight.w600
                            : FontWeight.w500,
                        color: tab.index == selected
                            ? scheme.onSurface
                            : scheme.onSurfaceVariant,
                        height: 1.1,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _HomeIndicator extends StatelessWidget {
  const _HomeIndicator();

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      height: 18,
      color: scheme.surfaceContainer,
      alignment: Alignment.center,
      child: Container(
        width: 112,
        height: 4.5,
        decoration: BoxDecoration(
          color: scheme.onSurface.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(3),
        ),
      ),
    );
  }
}

// ===========================================================================
// Shared bits
// ===========================================================================

class _Avatar extends StatelessWidget {
  const _Avatar({required this.size, this.ring = Colors.white, this.online = false});

  final double size;
  final Color ring;
  final bool online;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        Container(
          width: size,
          height: size,
          padding: EdgeInsets.all(size > 48 ? 2.5 : 1.5),
          decoration: BoxDecoration(shape: BoxShape.circle, color: ring),
          child: ClipOval(
            child: Image.asset(
              PortfolioData.avatarAsset,
              fit: BoxFit.cover,
              cacheWidth: 240,
              errorBuilder: (_, _, _) => Container(
                color: AppColors.brandDeep,
                alignment: Alignment.center,
                child: Text(
                  'AS',
                  style: _t(size * 0.32,
                      weight: FontWeight.w700, color: Colors.white),
                ),
              ),
            ),
          ),
        ),
        if (online)
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: size * 0.28,
              height: size * 0.28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.accentMint,
                border: Border.all(
                  color: Theme.of(context).colorScheme.surface,
                  width: 2,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.color,
    this.icon,
    this.logo,
  });

  final String label;
  final Color color;
  final IconData? icon;
  final String? logo;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (logo != null) ...<Widget>[
            SvgPicture.asset(
              logo!,
              width: 11,
              height: 11,
              colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
            ),
            const SizedBox(width: 4),
          ] else if (icon != null) ...<Widget>[
            Icon(icon, size: 11, color: color),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: _t(10.5, weight: FontWeight.w600, color: color, height: 1.2),
            ),
          ),
        ],
      ),
    );
  }
}

/// Screenshot thumbnail that never shows a broken-image box.
class _Shot extends StatelessWidget {
  const _Shot({required this.project, this.radius = 14});

  final Project project;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final String? asset = project.cover;
    final Widget fallback = Container(
      color: project.accent.withValues(alpha: 0.25),
      alignment: Alignment.center,
      child: Icon(project.icon, size: 36, color: project.accent),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: asset == null
          ? fallback
          : Image.asset(
              asset,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              cacheWidth: 360,
              errorBuilder: (_, _, _) => fallback,
            ),
    );
  }
}

// ===========================================================================
// Home
// ===========================================================================

class _HomeScreen extends StatelessWidget {
  const _HomeScreen({required this.onNavigate});

  final ValueChanged<int> onNavigate;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Color muted = scheme.onSurfaceVariant;

    final Project latest = PortfolioData.projects.firstWhere(
      (Project p) => p.name == 'Disposable24x7',
      orElse: () => PortfolioData.projects.first,
    );

    return _fixed(
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          // Gradient header with the stats card overlapping its lower edge.
          SizedBox(
            height: 176,
            child: Stack(
              children: <Widget>[
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: 144,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(18, 4, 18, 0),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: <Color>[
                          AppColors.brandDeep,
                          AppColors.brand,
                          AppColors.brandAccent,
                        ],
                      ),
                      borderRadius: BorderRadius.vertical(
                        bottom: Radius.circular(28),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                'Hello, recruiter',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: _t(11.5,
                                    color:
                                        Colors.white.withValues(alpha: 0.8)),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Container(
                                    width: 6,
                                    height: 6,
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: AppColors.accentMint,
                                    ),
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    PortfolioData.availabilityLabel,
                                    style: _t(10,
                                        weight: FontWeight.w600,
                                        color: Colors.white),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: <Widget>[
                            const _Avatar(size: 62),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    PortfolioData.name,
                                    style: _t(19,
                                        weight: FontWeight.w700,
                                        color: Colors.white,
                                        display: true,
                                        height: 1.2),
                                  ),
                                  Text(
                                    PortfolioData.role,
                                    style: _t(12.5,
                                        weight: FontWeight.w500,
                                        color: Colors.white
                                            .withValues(alpha: 0.88)),
                                  ),
                                  const SizedBox(height: 2),
                                  Row(
                                    children: <Widget>[
                                      Icon(
                                        Icons.place_outlined,
                                        size: 12,
                                        color: Colors.white
                                            .withValues(alpha: 0.75),
                                      ),
                                      const SizedBox(width: 3),
                                      Text(
                                        PortfolioData.shortLocation,
                                        style: _t(10.5,
                                            color: Colors.white
                                                .withValues(alpha: 0.75)),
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
                ),
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 0,
                  height: 62,
                  child: Container(
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainer,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.14),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Row(
                      children: <Widget>[
                        _HomeStat(
                          value: '${PortfolioData.playStoreAppCount}',
                          label: 'Apps live',
                        ),
                        _divider(scheme),
                        const _HomeStat(value: '100K+', label: 'Downloads'),
                        _divider(scheme),
                        const _HomeStat(
                          value: PortfolioData.yearsOfExperience,
                          label: 'Years',
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('About me',
                    style: _t(13.5, weight: FontWeight.w700, display: true)),
                const SizedBox(height: 5),
                Text(
                  PortfolioData.phoneAboutBlurb,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: _t(12, color: muted, height: 1.45),
                ),
                const SizedBox(height: 14),
                Row(
                  children: <Widget>[
                    _QuickAction(
                      icon: Icons.apps_rounded,
                      label: 'My apps',
                      color: AppColors.brand,
                      onTap: () => onNavigate(PhoneTab.apps.index),
                    ),
                    const SizedBox(width: 10),
                    _QuickAction(
                      icon: Icons.description_outlined,
                      label: 'Resume',
                      color: const Color(0xFF8B5CF6),
                      onTap: () => onNavigate(PhoneTab.resume.index),
                    ),
                    const SizedBox(width: 10),
                    _QuickAction(
                      icon: Icons.chat_bubble_outline_rounded,
                      label: 'Chat',
                      color: const Color(0xFF10B981),
                      onTap: () => onNavigate(PhoneTab.chat.index),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Material(
                  color: scheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => onNavigate(PhoneTab.apps.index),
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Row(
                        children: <Widget>[
                          SizedBox(
                            width: 46,
                            height: 46,
                            child: _Shot(project: latest, radius: 11),
                          ),
                          const SizedBox(width: 11),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  'Latest release',
                                  style: _t(10,
                                      weight: FontWeight.w600,
                                      color: scheme.primary),
                                ),
                                Text(
                                  latest.name,
                                  style: _t(13.5, weight: FontWeight.w700),
                                ),
                                Text(
                                  'Customer + delivery partner apps',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: _t(10.5, color: muted),
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.chevron_right_rounded,
                              size: 20, color: muted),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text('Top skills',
                    style: _t(13.5, weight: FontWeight.w700, display: true)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: <Widget>[
                    for (final Skill s in PortfolioData.heroSkillChips)
                      _Pill(
                        label: s.name,
                        color: s.color,
                        icon: s.icon,
                        logo: s.logo,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static Widget _divider(ColorScheme scheme) => Container(
        width: 1,
        height: 28,
        color: scheme.outlineVariant.withValues(alpha: 0.5),
      );
}

class _HomeStat extends StatelessWidget {
  const _HomeStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Text(
            value,
            style: _t(17,
                weight: FontWeight.w700,
                display: true,
                color: scheme.primary,
                height: 1.2),
          ),
          Text(label, style: _t(10.5, color: scheme.onSurfaceVariant)),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Expanded(
      child: Material(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: SizedBox(
            height: 68,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 17, color: color),
                ),
                const SizedBox(height: 6),
                Text(label, style: _t(11, weight: FontWeight.w600)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ===========================================================================
// Apps: carousel -> detail, inside a nested Navigator
// ===========================================================================

class _AppsTab extends StatefulWidget {
  const _AppsTab({required this.autoplay});

  final bool autoplay;

  @override
  State<_AppsTab> createState() => _AppsTabState();
}

class _AppsTabState extends State<_AppsTab> {
  /// A nested navigator needs its own hero controller for its Hero widgets
  /// to fly between routes.
  final HeroController _heroController =
      MaterialApp.createMaterialHeroController();

  @override
  void dispose() {
    _heroController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return HeroControllerScope(
      controller: _heroController,
      child: Navigator(
        onGenerateRoute: (RouteSettings settings) => PageRouteBuilder<void>(
          settings: settings,
          pageBuilder: (BuildContext context, _, _) =>
              _AppsList(autoplay: widget.autoplay),
        ),
      ),
    );
  }
}

class _AppsList extends StatefulWidget {
  const _AppsList({required this.autoplay});

  final bool autoplay;

  @override
  State<_AppsList> createState() => _AppsListState();
}

class _AppsListState extends State<_AppsList> {
  final List<Project> _projects = PortfolioData.projects;
  late final PageController _controller =
      PageController(viewportFraction: 0.62);
  int _page = 0;
  Timer? _autoplay;

  @override
  void initState() {
    super.initState();
    if (widget.autoplay) {
      _autoplay = Timer.periodic(const Duration(milliseconds: 1300), (_) {
        if (!mounted || !_controller.hasClients) return;
        _controller.animateToPage(
          (_page + 1) % _projects.length,
          duration: const Duration(milliseconds: 520),
          curve: Curves.easeOutCubic,
        );
      });
    }
  }

  @override
  void didUpdateWidget(_AppsList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.autoplay) _autoplay?.cancel();
  }

  @override
  void dispose() {
    _autoplay?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _open(Project project) {
    _autoplay?.cancel();
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 460),
        reverseTransitionDuration: const Duration(milliseconds: 360),
        pageBuilder: (BuildContext context, _, _) =>
            _AppDetail(project: project),
        transitionsBuilder: (BuildContext context, Animation<double> a, _,
            Widget child) {
          final Animation<double> curved =
              CurvedAnimation(parent: a, curve: Curves.easeOutCubic);
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.04),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Project current = _projects[_page];

    return Material(
      color: scheme.surface,
      child: _fixed(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 6, 18, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('My Apps',
                      style: _t(21, weight: FontWeight.w700, display: true)),
                  const SizedBox(height: 2),
                  Text(
                    '${PortfolioData.playStoreAppCount} live on Google Play · '
                    'swipe to browse',
                    style: _t(11.5, color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 318,
              child: PageView.builder(
                controller: _controller,
                itemCount: _projects.length,
                onPageChanged: (int i) => setState(() => _page = i),
                itemBuilder: (BuildContext context, int i) {
                  return AnimatedBuilder(
                    animation: _controller,
                    builder: (BuildContext context, Widget? child) {
                      double distance = (_page - i).toDouble();
                      if (_controller.hasClients &&
                          _controller.position.haveDimensions) {
                        distance = (_controller.page ?? _page.toDouble()) - i;
                      }
                      final double t = distance.abs().clamp(0.0, 1.0);
                      return Transform.scale(
                        scale: 1 - t * 0.14,
                        child: Opacity(opacity: 1 - t * 0.45, child: child),
                      );
                    },
                    child: GestureDetector(
                      onTap: () => _open(_projects[i]),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            Expanded(
                              child: Hero(
                                tag: 'phone-app-${_projects[i].name}',
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(18),
                                    boxShadow: <BoxShadow>[
                                      BoxShadow(
                                        color: _projects[i]
                                            .accent
                                            .withValues(alpha: 0.35),
                                        blurRadius: 18,
                                        offset: const Offset(0, 8),
                                      ),
                                    ],
                                  ),
                                  child: _Shot(
                                    project: _projects[i],
                                    radius: 18,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                child: Column(
                  key: ValueKey<String>(current.name),
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Text(
                      current.name,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _t(15, weight: FontWeight.w700, display: true),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      current.metric ?? current.tagline,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _t(11.5,
                          weight: FontWeight.w600, color: current.accent),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                for (int i = 0; i < _projects.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 240),
                    margin: const EdgeInsets.symmetric(horizontal: 2.5),
                    width: i == _page ? 16 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: i == _page
                          ? scheme.primary
                          : scheme.onSurfaceVariant.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Center(
              child: _Pill(
                label: 'Tap a card for details',
                color: scheme.primary,
                icon: Icons.touch_app_outlined,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AppDetail extends StatelessWidget {
  const _AppDetail({required this.project});

  final Project project;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final ProjectLink? link = project.primaryLink;

    return Material(
      color: scheme.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 14, 4),
            child: Row(
              children: <Widget>[
                IconButton(
                  tooltip: 'Back',
                  visualDensity: VisualDensity.compact,
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(Icons.arrow_back_rounded, size: 20),
                ),
                Expanded(
                  child: Text(
                    project.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _t(15.5, weight: FontWeight.w700, display: true),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _fixed(
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        SizedBox(
                          width: 108,
                          height: 192,
                          child: Hero(
                            tag: 'phone-app-${project.name}',
                            child: _Shot(project: project, radius: 14),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                project.tagline,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: _t(12.5, weight: FontWeight.w600),
                              ),
                              const SizedBox(height: 8),
                              if (project.metric != null)
                                _Pill(
                                  label: project.metric!,
                                  color: project.accent,
                                  icon: Icons.trending_up_rounded,
                                ),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 5,
                                runSpacing: 5,
                                children: <Widget>[
                                  for (final String tech
                                      in project.technologies.take(5))
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 7,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: scheme.surfaceContainerHighest,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        tech,
                                        style: _t(9.5,
                                            weight: FontWeight.w500,
                                            height: 1.2),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text('Highlights',
                        style:
                            _t(13.5, weight: FontWeight.w700, display: true)),
                    const SizedBox(height: 8),
                    for (final String feature in project.features.take(4))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 7),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Padding(
                              padding: const EdgeInsets.only(top: 1),
                              child: Icon(Icons.check_circle_rounded,
                                  size: 14, color: project.accent),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                feature,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: _t(11.5,
                                    color: scheme.onSurfaceVariant,
                                    height: 1.35),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          if (link != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 6, 18, 12),
              child: SizedBox(
                height: 42,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: project.accent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                    textStyle: _t(12.5, weight: FontWeight.w600),
                  ),
                  onPressed: () => Launcher.open(context, link.url),
                  icon: Icon(link.icon, size: 17),
                  label: Text('Open on ${link.label}'),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ===========================================================================
// Resume
// ===========================================================================

class _ResumeScreen extends StatefulWidget {
  const _ResumeScreen({required this.autoplay});

  final bool autoplay;

  @override
  State<_ResumeScreen> createState() => _ResumeScreenState();
}

class _ResumeScreenState extends State<_ResumeScreen> {
  static const List<String> _segments = <String>[
    'Experience',
    'Skills',
    'Education',
  ];

  int _segment = 0;
  bool _busy = false;
  Timer? _autoplay;

  @override
  void initState() {
    super.initState();
    if (widget.autoplay) {
      _autoplay = Timer.periodic(const Duration(milliseconds: 1350), (_) {
        if (!mounted) return;
        setState(() => _segment = (_segment + 1) % _segments.length);
      });
    }
  }

  @override
  void didUpdateWidget(_ResumeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.autoplay) _autoplay?.cancel();
  }

  @override
  void dispose() {
    _autoplay?.cancel();
    super.dispose();
  }

  Future<void> _download() async {
    setState(() => _busy = true);
    final bool ok = await ResumeService.download();
    if (!mounted) return;
    setState(() => _busy = false);
    if (!ok) {
      ScaffoldMessenger.maybeOf(context)
        ?..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Resume download is unavailable.')),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 6, 18, 0),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('Resume',
                        style: _t(21, weight: FontWeight.w700, display: true)),
                    const SizedBox(height: 2),
                    Text(
                      '${PortfolioData.role} · '
                      '${PortfolioData.yearsOfExperience} years',
                      style: _t(11.5, color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              _Avatar(size: 40, ring: scheme.primary),
            ],
          ),
        ),
        const SizedBox(height: 14),
        // Segmented control.
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 18),
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Row(
            children: <Widget>[
              for (int i = 0; i < _segments.length; i++)
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      _autoplay?.cancel();
                      setState(() => _segment = i);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 240),
                      height: 30,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: i == _segment
                            ? scheme.surfaceContainer
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: i == _segment
                            ? <BoxShadow>[
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.1),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ]
                            : null,
                      ),
                      child: Text(
                        _segments[i],
                        style: _t(11.5,
                            weight: FontWeight.w600,
                            color: i == _segment
                                ? scheme.primary
                                : scheme.onSurfaceVariant),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Expanded(
          child: ClipRect(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 360),
              switchInCurve: const Interval(0.45, 1, curve: Curves.easeOut),
              switchOutCurve: const Interval(0.55, 1, curve: Curves.easeIn),
              layoutBuilder: _topLayout,
              child: KeyedSubtree(
                key: ValueKey<int>(_segment),
                child: _fixed(
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: switch (_segment) {
                      0 => const _ExperiencePane(),
                      1 => const _SkillsPane(),
                      _ => const _EducationPane(),
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
          child: SizedBox(
            height: 42,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
                textStyle: _t(12.5, weight: FontWeight.w600),
              ),
              onPressed: _busy ? null : _download,
              icon: const Icon(Icons.file_download_outlined, size: 18),
              label: Text(_busy ? 'Preparing…' : 'Download CV (PDF)'),
            ),
          ),
        ),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.color,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String? trailing;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Color tint = color ?? scheme.primary;

    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: tint.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: tint),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: _t(12.5, weight: FontWeight.w700)),
                Text(subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _t(11, color: tint, weight: FontWeight.w500)),
                if (trailing != null)
                  Text(trailing!,
                      style: _t(10.5, color: scheme.onSurfaceVariant)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ExperiencePane extends StatelessWidget {
  const _ExperiencePane();

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final ExperienceItem job = PortfolioData.experience.first;
    final List<String> lines = PortfolioData.phoneResumeHighlights;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _InfoCard(
          icon: Icons.work_outline_rounded,
          title: job.role,
          subtitle: job.company,
          trailing: job.period,
        ),
        const SizedBox(height: 12),
        for (int i = 0; i < lines.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                SizedBox(
                  width: 18,
                  child: Column(
                    children: <Widget>[
                      const SizedBox(height: 4),
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: scheme.primary,
                        ),
                      ),
                      if (i != lines.length - 1)
                        Expanded(
                          child: Container(
                            width: 1.5,
                            color: scheme.primary.withValues(alpha: 0.25),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text(lines[i], style: _t(11.5, height: 1.3)),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _SkillsPane extends StatelessWidget {
  const _SkillsPane();

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: <Widget>[
        for (final Skill s in PortfolioData.allSkills)
          _Pill(label: s.name, color: s.color),
      ],
    );
  }
}

class _EducationPane extends StatelessWidget {
  const _EducationPane();

  @override
  Widget build(BuildContext context) {
    final EducationItem edu = PortfolioData.education.first;
    return Column(
      children: <Widget>[
        _InfoCard(
          icon: Icons.school_outlined,
          title: edu.degree,
          subtitle: edu.institution,
          trailing: edu.period,
          color: const Color(0xFF8B5CF6),
        ),
        const SizedBox(height: 10),
        const _InfoCard(
          icon: Icons.forum_outlined,
          title: 'Client communication',
          subtitle: 'Calls, meetings & demos',
          color: Color(0xFFEC4899),
        ),
        const SizedBox(height: 10),
        const _InfoCard(
          icon: Icons.translate_rounded,
          title: 'Languages',
          subtitle: 'English, Hindi',
          color: Color(0xFF10B981),
        ),
      ],
    );
  }
}

// ===========================================================================
// Chat
// ===========================================================================

class _ChatScreen extends StatefulWidget {
  const _ChatScreen();

  @override
  State<_ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<_ChatScreen> {
  final List<String> _messages = PortfolioData.phoneChatMessages;
  int _shown = 0;
  bool _typing = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _next();
  }

  /// Shows a typing indicator, then the next message, until all are out.
  void _next() {
    if (_shown >= _messages.length) return;
    _timer = Timer(Duration(milliseconds: _shown == 0 ? 250 : 320), () {
      if (!mounted) return;
      setState(() => _typing = true);
      _timer = Timer(const Duration(milliseconds: 480), () {
        if (!mounted) return;
        setState(() {
          _typing = false;
          _shown++;
        });
        _next();
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool done = _shown >= _messages.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Container(
          padding: const EdgeInsets.fromLTRB(16, 2, 16, 10),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: scheme.outlineVariant.withValues(alpha: 0.4),
              ),
            ),
          ),
          child: Row(
            children: <Widget>[
              _Avatar(size: 38, ring: scheme.primary, online: true),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(PortfolioData.name,
                        style: _t(14, weight: FontWeight.w700)),
                    Text(
                      _typing ? 'typing…' : 'online',
                      style: _t(11,
                          color: AppColors.accentMintFor(
                              Theme.of(context).brightness)),
                    ),
                  ],
                ),
              ),
              Icon(Icons.videocam_outlined, size: 21, color: scheme.primary),
              const SizedBox(width: 14),
              Icon(Icons.call_outlined, size: 19, color: scheme.primary),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            // Anchored to the bottom like a real chat; older messages clip
            // off the top if the thread outgrows the screen.
            reverse: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Center(
                  child: _Pill(
                    label: 'Today',
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 10),
                for (int i = 0; i < _shown; i++) _Bubble(text: _messages[i]),
                if (_typing) const _TypingBubble(),
              ],
            ),
          ),
        ),
        AnimatedOpacity(
          duration: const Duration(milliseconds: 300),
          opacity: done ? 1 : 0,
          child: IgnorePointer(
            ignoring: !done,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                alignment: WrapAlignment.end,
                children: <Widget>[
                  _Reply(
                    label: 'Email me',
                    icon: Icons.alternate_email_rounded,
                    onTap: () => Launcher.open(
                      context,
                      Launcher.mailTo(
                        address: PortfolioData.email,
                        subject: 'Opportunity for a Flutter Developer',
                      ),
                    ),
                  ),
                  _Reply(
                    label: 'Call',
                    icon: Icons.call_outlined,
                    onTap: () => Launcher.open(
                        context, 'tel:${PortfolioData.phoneDialable}'),
                  ),
                  _Reply(
                    label: 'LinkedIn',
                    icon: Icons.business_center_outlined,
                    onTap: () =>
                        Launcher.open(context, PortfolioData.linkedInUrl),
                  ),
                  _Reply(
                    label: 'Get CV',
                    icon: Icons.file_download_outlined,
                    onTap: ResumeService.download,
                  ),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
          child: Material(
            color: scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(20),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => Launcher.open(
                context,
                Launcher.mailTo(address: PortfolioData.email),
              ),
              child: SizedBox(
                height: 40,
                child: Row(
                  children: <Widget>[
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        'Message Arun…',
                        style: _t(12, color: scheme.onSurfaceVariant),
                      ),
                    ),
                    Container(
                      width: 32,
                      height: 32,
                      margin: const EdgeInsets.only(right: 4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: scheme.primary,
                      ),
                      child: Icon(Icons.send_rounded,
                          size: 15, color: scheme.onPrimary),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
      builder: (BuildContext context, double t, Widget? child) => Opacity(
        opacity: t,
        child: Transform.translate(offset: Offset(0, 8 * (1 - t)), child: child),
      ),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 232),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: scheme.surfaceContainer,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(4),
                topRight: Radius.circular(16),
                bottomLeft: Radius.circular(16),
                bottomRight: Radius.circular(16),
              ),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: Text(text, style: _t(12, height: 1.38)),
          ),
        ),
      ),
    );
  }
}

class _TypingBubble extends StatefulWidget {
  const _TypingBubble();

  @override
  State<_TypingBubble> createState() => _TypingBubbleState();
}

class _TypingBubbleState extends State<_TypingBubble>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: AnimatedBuilder(
        animation: _c,
        builder: (BuildContext context, _) => Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (int i = 0; i < 3; i++)
              Container(
                width: 6,
                height: 6,
                margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: scheme.onSurfaceVariant.withValues(
                    alpha: 0.3 + 0.6 * _wave(_c.value, i),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Each dot peaks a third of a cycle after the previous one.
  static double _wave(double t, int i) {
    final double phase = (t - i / 3) % 1.0;
    return phase < 0.5 ? phase * 2 : (1 - phase) * 2;
  }
}

class _Reply extends StatelessWidget {
  const _Reply({required this.label, required this.icon, required this.onTap});

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.primary.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(icon, size: 13, color: scheme.primary),
              const SizedBox(width: 5),
              Text(label,
                  style: _t(11,
                      weight: FontWeight.w600,
                      color: scheme.primary,
                      height: 1.2)),
            ],
          ),
        ),
      ),
    );
  }
}
