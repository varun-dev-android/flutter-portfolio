import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:arun_portfolio/app.dart';
import 'package:arun_portfolio/core/utils/responsive.dart';
import 'package:arun_portfolio/navigation/mobile_nav_drawer.dart';

/// Widths worth guarding: a small phone, a common phone, a portrait tablet,
/// the nav-collapse boundary, a laptop and a wide desktop.
const List<({String name, Size size})> _breakpoints = <({String name, Size size})>[
  (name: 'small phone', size: Size(360, 780)),
  (name: 'phone', size: Size(390, 844)),
  (name: 'large phone', size: Size(430, 932)),
  (name: 'tablet portrait', size: Size(768, 1024)),
  (name: 'tablet landscape', size: Size(1024, 768)),
  (name: 'nav collapse edge', size: Size(1180, 900)),
  (name: 'laptop', size: Size(1366, 900)),
  (name: 'desktop', size: Size(1440, 1000)),
  (name: 'wide desktop', size: Size(1920, 1080)),
];

void main() {
  group('Responsive layout', () {
    for (final ({String name, Size size}) bp in _breakpoints) {
      testWidgets('renders the whole page at ${bp.name} (${bp.size.width}px) '
          'with no overflow', (WidgetTester tester) async {
        tester.view.physicalSize = bp.size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(const PortfolioApp());
        await tester.pump(const Duration(milliseconds: 200));

        expect(
          tester.takeException(),
          isNull,
          reason: 'Initial layout overflowed at ${bp.name}',
        );

        // Walk the entire page. A RenderFlex overflow anywhere below the fold
        // would otherwise go unnoticed, since it only asserts during layout of
        // the section it happens in.
        final Finder scrollable = find.byType(Scrollable).first;
        for (int i = 0; i < 40; i++) {
          await tester.drag(scrollable, const Offset(0, -600));
          await tester.pump(const Duration(milliseconds: 40));

          expect(
            tester.takeException(),
            isNull,
            reason: 'Overflow after scroll step $i at ${bp.name}',
          );
        }
      });
    }

    testWidgets('nav collapses to a drawer at and below the breakpoint',
        (WidgetTester tester) async {
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      // Just inside the collapse threshold.
      tester.view.physicalSize =
          const Size(Responsive.navCollapseWidth - 1, 900);
      await tester.pumpWidget(const PortfolioApp());
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.byIcon(Icons.menu_rounded), findsOneWidget);
      expect(find.byType(MobileNavDrawer), findsNothing,
          reason: 'Drawer should exist but stay closed until opened');

      // Just outside it — the full link row takes over.
      tester.view.physicalSize =
          const Size(Responsive.navCollapseWidth + 1, 900);
      await tester.pumpWidget(const PortfolioApp());
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.byIcon(Icons.menu_rounded), findsNothing);
    });

    testWidgets('drawer opens from the menu button and lists the sections',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const PortfolioApp());
      await tester.pump(const Duration(milliseconds: 200));

      await tester.tap(find.byIcon(Icons.menu_rounded));
      for (int i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }

      expect(find.byType(MobileNavDrawer), findsOneWidget);
      expect(find.text('Dark mode'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
