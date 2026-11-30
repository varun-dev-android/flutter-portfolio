import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:arun_portfolio/core/theme/app_theme.dart';
import 'package:arun_portfolio/data/portfolio_data.dart';
import 'package:arun_portfolio/widgets/live_phone/live_phone_demo.dart';

Future<void> _pumpPhone(WidgetTester tester) async {
  tester.view.physicalSize = const Size(500, 900);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.dark(),
      home: const Scaffold(
        body: Center(child: LivePhoneDemo()),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 100));
}

Future<void> _settle(WidgetTester tester) async {
  for (int i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('opens on the profile screen', (WidgetTester tester) async {
    await _pumpPhone(tester);

    expect(find.text(PortfolioData.name), findsOneWidget);
    expect(find.text('About me'), findsOneWidget);
    expect(find.text('Latest release'), findsOneWidget);
  });

  testWidgets('tour advances on its own until the visitor touches the phone',
      (WidgetTester tester) async {
    await _pumpPhone(tester);

    await tester.pump(const Duration(milliseconds: 4300));
    await _settle(tester);
    expect(find.text('My Apps'), findsOneWidget);

    // Touching the phone stops the tour for good.
    await tester.tap(find.text('Resume').last);
    await _settle(tester);
    expect(find.text('Download CV (PDF)'), findsOneWidget);

    await tester.pump(const Duration(seconds: 10));
    await _settle(tester);
    expect(find.text('Download CV (PDF)'), findsOneWidget);
  });

  testWidgets('tapping an app card opens its detail page and back returns',
      (WidgetTester tester) async {
    await _pumpPhone(tester);

    await tester.tap(find.text('Apps'));
    await _settle(tester);

    final String first = PortfolioData.projects.first.name;
    await tester.tap(find.byType(PageView));
    await _settle(tester);

    expect(find.text('Highlights'), findsOneWidget);
    expect(find.text(first), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await _settle(tester);
    expect(find.text('Highlights'), findsNothing);
    expect(find.text('My Apps'), findsOneWidget);
  });

  testWidgets('chat types out every message, then offers quick replies',
      (WidgetTester tester) async {
    await _pumpPhone(tester);

    await tester.tap(find.text('Chat').last);
    for (int i = 0; i < 60; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    for (final String message in PortfolioData.phoneChatMessages) {
      expect(find.text(message), findsOneWidget);
    }
    expect(find.text('Email me'), findsOneWidget);
    expect(find.text('Get CV'), findsOneWidget);
  });
}
