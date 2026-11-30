import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:arun_portfolio/app.dart';
import 'package:arun_portfolio/data/models.dart';
import 'package:arun_portfolio/data/portfolio_data.dart';
import 'package:arun_portfolio/sections/contact_section.dart';
import 'package:arun_portfolio/widgets/buttons.dart';

/// A desktop-sized surface so the wide layout branches are exercised.
Future<void> _pumpPortfolio(WidgetTester tester, {Size? size}) async {
  tester.view.physicalSize = size ?? const Size(1440, 1000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(const PortfolioApp());
  // The ambient background animation loops forever, so `pumpAndSettle` can
  // never return here. Pump a fixed number of frames instead.
  for (int i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 150));
  }
}

/// Scrolls the single-page layout until the contact form is actually inside
/// the viewport.
///
/// A plain `find.text` is not enough here: the page is one long
/// [SingleChildScrollView], so every section is built and findable from the
/// first frame regardless of where it sits vertically. The loop therefore
/// checks the widget's real position rather than its existence.
Future<void> _scrollToContactForm(WidgetTester tester) async {
  final Finder scrollable = find.byType(Scrollable).first;
  final Finder target = _submitButton;
  final double viewportHeight = tester.view.physicalSize.height /
      tester.view.devicePixelRatio;

  for (int i = 0; i < 80; i++) {
    expect(target, findsOneWidget);
    final double dy = tester.getTopLeft(target).dy;
    if (dy > 0 && dy < viewportHeight - 80) {
      // Let the section's reveal animation finish so the form is at its
      // final position before anything is tapped.
      for (int f = 0; f < 8; f++) {
        await tester.pump(const Duration(milliseconds: 120));
      }
      return;
    }

    await tester.drag(scrollable, const Offset(0, -700));
    await tester.pump(const Duration(milliseconds: 50));
  }

  fail('Contact form never scrolled into view.');
}

/// The contact form's submit button — the tap target, as opposed to the text
/// label painted inside it.
final Finder _submitButton = find.descendant(
  of: find.byType(ContactForm),
  matching: find.byType(PrimaryButton),
);

void main() {
  group('Portfolio renders', () {
    testWidgets('hero shows the name, headline and calls to action',
        (WidgetTester tester) async {
      await _pumpPortfolio(tester);

      expect(find.text(PortfolioData.heroGreeting), findsOneWidget);
      expect(find.text('View My Projects'), findsOneWidget);
      expect(find.text('Download Resume'), findsOneWidget);
      expect(find.text('Contact Me'), findsOneWidget);
    });

    testWidgets('nav bar lists every section link',
        (WidgetTester tester) async {
      await _pumpPortfolio(tester);

      for (final NavItem item in PortfolioData.navItems) {
        expect(
          find.text(item.label),
          findsWidgets,
          reason: 'Nav link "${item.label}" should be rendered',
        );
      }
    });

    testWidgets('collapses to a menu button on mobile widths',
        (WidgetTester tester) async {
      await _pumpPortfolio(tester, size: const Size(390, 844));

      expect(find.byIcon(Icons.menu_rounded), findsOneWidget);
    });
  });

  group('Theme', () {
    testWidgets('toggle switches between dark and light',
        (WidgetTester tester) async {
      await _pumpPortfolio(tester);

      // Starts dark, so the toggle offers the light-mode icon.
      expect(find.byIcon(Icons.light_mode_outlined), findsOneWidget);

      await tester.tap(find.byIcon(Icons.light_mode_outlined));
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byIcon(Icons.dark_mode_outlined), findsOneWidget);
    });
  });

  group('Contact form validation', () {
    testWidgets('rejects an empty submission with field errors',
        (WidgetTester tester) async {
      await _pumpPortfolio(tester);

      // Bring the contact section into view before interacting with it.
      await _scrollToContactForm(tester);

      await tester.tap(_submitButton);
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Please enter your name.'), findsOneWidget);
      expect(find.text('Please enter your email address.'), findsOneWidget);
      expect(find.text('Please add a subject.'), findsOneWidget);
      expect(find.text('Please write a message.'), findsOneWidget);
    });

    testWidgets('rejects a malformed email address',
        (WidgetTester tester) async {
      await _pumpPortfolio(tester);

      await _scrollToContactForm(tester);

      final Finder emailField = find.widgetWithText(
        TextFormField,
        'jane@company.com',
      );
      expect(emailField, findsOneWidget);

      await tester.enterText(emailField, 'not-an-email');
      await tester.pump(const Duration(milliseconds: 120));

      // Focusing a field can scroll it into view, which moves the button.
      // Re-anchor before tapping rather than trusting the earlier position.
      await _scrollToContactForm(tester);

      await tester.tap(_submitButton);
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Enter a valid email address.'), findsOneWidget);
    });
  });

  group('Content integrity', () {
    test('every project has a description, tech stack and features', () {
      expect(PortfolioData.projects, isNotEmpty);

      for (final Project project in PortfolioData.projects) {
        expect(project.name, isNotEmpty);
        expect(project.description, isNotEmpty);
        expect(project.technologies, isNotEmpty,
            reason: '${project.name} needs a tech stack');
        expect(project.features, isNotEmpty,
            reason: '${project.name} needs feature bullets');
      }
    });

    test('all showcased projects are present', () {
      final Set<String> names =
          PortfolioData.projects.map((Project p) => p.name).toSet();

      expect(
        names,
        containsAll(<String>[
          'Astro Saath',
          'Mobix WP',
          'Mobix Commerce',
          'Mobix',
          'Chokidaar HRM',
          'AstroLove',
          'AstroOne',
          'Astro Saath for Astrologer',
          'Disposable24x7',
          'Disposable24x7 Driver',
        ]),
      );
    });

    test('every project link is an absolute https URL', () {
      for (final Project project in PortfolioData.projects) {
        expect(project.links, isNotEmpty,
            reason: '${project.name} should have at least one destination');
        for (final ProjectLink link in project.links) {
          expect(link.label, isNotEmpty);
          expect(link.url, isNotEmpty,
              reason: '${project.name}: "${link.label}" has no URL');
          final Uri uri = Uri.parse(link.url);
          expect(uri.isAbsolute, isTrue);
          expect(uri.scheme, 'https');
        }
      }
    });

    test('every project ships at least one screenshot', () {
      for (final Project project in PortfolioData.projects) {
        expect(project.screenshots, isNotEmpty,
            reason: '${project.name} has no screenshots');
      }
    });

    test('bundled screenshots exist for the projects that declare them',
        () async {
      for (final Project project in PortfolioData.projects) {
        for (final String asset in project.screenshots) {
          final ByteData data = await rootBundle.load(asset);
          expect(data.lengthInBytes, greaterThan(0),
              reason: '${project.name}: missing asset $asset');
        }
      }
    });

    test('every skill named in the brief is showcased', () {
      final Set<String> skills =
          PortfolioData.allSkills.map((Skill s) => s.name).toSet();

      expect(
        skills,
        containsAll(<String>[
          'Flutter', 'Dart', 'Firebase Auth', 'Firestore', 'REST APIs',
          'Dio', 'GetX', 'Provider', 'Riverpod', 'Google Maps API',
          'Payment Gateways', 'GraphQL', 'Shopify', 'BigCommerce',
          'WooCommerce', 'Git', 'GitHub', 'Postman', 'Figma',
          'Node.js', 'Claude AI', 'Client Communication',
        ]),
      );

      // Withdrawn from the skills grid: the individual gateways are now
      // covered by the single "Payment Gateways" entry.
      expect(skills, isNot(contains('Bloc')));
      expect(skills, isNot(contains('Razorpay')));
      expect(skills, isNot(contains('Cashfree')));
    });

    test('hero chips resolve to real skills', () {
      expect(PortfolioData.heroSkillChips, hasLength(5));
      for (final Skill skill in PortfolioData.heroSkillChips) {
        expect(PortfolioData.allSkills, contains(skill));
      }
    });

    test('no contact channel points at an unresolved placeholder', () {
      for (final ContactChannel channel in PortfolioData.contactChannels) {
        if (!channel.isTappable) continue;
        expect(channel.url, isNot(contains('_FILL_IN')));
        expect(channel.url, isNot(equals('#')));
      }
    });

    test('every published app links to a real Play Store listing', () {
      const List<String> published = <String>[
        'AstroOne',
        'Astro Saath',
        'Astro Saath for Astrologer',
        'AstroLove',
        'Mobix',
        'Mobix Commerce',
        'Mobix WP',
        'Chokidaar HRM',
      ];

      for (final String name in published) {
        final Project project =
            PortfolioData.projects.firstWhere((Project p) => p.name == name);

        expect(project.hasLive, isTrue, reason: '$name needs a store link');
        expect(
          project.liveUrl,
          startsWith('https://play.google.com/store/apps/details?id='),
          reason: '$name store link should be a Play Store listing',
        );
      }
    });

    test('LinkedIn and employer links are absolute https URLs', () {
      for (final String url in <String>[
        PortfolioData.linkedInUrl,
        PortfolioData.companyUrl,
      ]) {
        expect(url, isNotEmpty);
        expect(Uri.parse(url).isAbsolute, isTrue);
        expect(Uri.parse(url).scheme, 'https');
      }
    });
  });
}
