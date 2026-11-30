import 'package:flutter/material.dart';

/// Holds the active [ThemeMode] and notifies the app when it changes.
///
/// Kept deliberately dependency-free: a [ValueNotifier] is all a two-state
/// toggle needs, so no state-management package is pulled in for it.
class ThemeController extends ValueNotifier<ThemeMode> {
  ThemeController([super.initial = ThemeMode.light]);

  bool get isDark => value == ThemeMode.dark;

  void toggle() => value = isDark ? ThemeMode.light : ThemeMode.dark;
}

/// Inherited access to the app-wide [ThemeController].
class ThemeScope extends InheritedNotifier<ThemeController> {
  const ThemeScope({
    super.key,
    required ThemeController controller,
    required super.child,
  }) : super(notifier: controller);

  static ThemeController of(BuildContext context) {
    final ThemeScope? scope =
        context.dependOnInheritedWidgetOfExactType<ThemeScope>();
    assert(scope != null, 'ThemeScope was not found in the widget tree.');
    return scope!.notifier!;
  }
}
