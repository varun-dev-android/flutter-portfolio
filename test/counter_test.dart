import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:arun_portfolio/app.dart';
import 'package:arun_portfolio/widgets/animated/animated_counter.dart';

void main() {
  testWidgets('hero stat counters count up to their real values',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const PortfolioApp());
    await tester.pump(const Duration(milliseconds: 100));

    // The stats strip sits just below the fold at these metrics, so scroll it
    // into view the way a reader would before asserting on the count-up.
    await tester.drag(
      find.byType(Scrollable).first,
      const Offset(0, -600),
    );

    // Long enough to cover the reveal stagger plus the 1.4s count-up.
    for (int i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }

    // Scoped to the counters themselves — bare digits like "10" also appear
    // elsewhere on the page, such as inside the live phone demo.
    Finder counterText(String value) => find.descendant(
          of: find.byType(AnimatedCounter),
          matching: find.text(value),
        );

    expect(counterText('20+'), findsOneWidget);
    expect(counterText('10'), findsOneWidget);
    expect(counterText('100K+'), findsOneWidget);
    expect(counterText('2+'), findsOneWidget);
  });
}
