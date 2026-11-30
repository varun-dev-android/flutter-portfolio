import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'core/theme/theme_controller.dart';
import 'data/portfolio_data.dart';
import 'screens/home_screen.dart';

/// Root widget: owns the theme controller and hands the light/dark themes to
/// [MaterialApp].
class PortfolioApp extends StatefulWidget {
  const PortfolioApp({super.key});

  @override
  State<PortfolioApp> createState() => _PortfolioAppState();
}

class _PortfolioAppState extends State<PortfolioApp> {
  final ThemeController _themeController = ThemeController(ThemeMode.light);

  @override
  void dispose() {
    _themeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ThemeScope(
      controller: _themeController,
      child: ValueListenableBuilder<ThemeMode>(
        valueListenable: _themeController,
        builder: (BuildContext context, ThemeMode mode, _) {
          return MaterialApp(
            // Used as the browser tab title.
            title: '${PortfolioData.name} — ${PortfolioData.role}',
            debugShowCheckedModeBanner: false,
            themeMode: mode,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            // The whole site is one scrolling page, so no route table is
            // needed — just the home screen.
            home: const HomeScreen(),
            builder: (BuildContext context, Widget? child) {
              // Pin text scaling within a sane range: the layout is tuned for
              // its own type scale, and an extreme browser zoom setting should
              // not be able to break it.
              final MediaQueryData media = MediaQuery.of(context);
              return MediaQuery(
                data: media.copyWith(
                  textScaler: media.textScaler.clamp(
                    minScaleFactor: 0.9,
                    maxScaleFactor: 1.25,
                  ),
                ),
                child: child ?? const SizedBox.shrink(),
              );
            },
          );
        },
      ),
    );
  }
}
