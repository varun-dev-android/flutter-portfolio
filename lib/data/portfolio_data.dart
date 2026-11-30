import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import 'models.dart';

/// Every piece of copy and content on the site lives here.
///
/// Sections read from this file only — no strings are hard-coded in widgets —
/// so the whole portfolio can be updated without touching layout code.
///
/// ---------------------------------------------------------------------------
/// BEFORE PUBLISHING: fill in the links marked `_FILL_IN`.
/// Anything left empty is hidden by the UI instead of pointing at a dead link.
/// ---------------------------------------------------------------------------
class PortfolioData {
  const PortfolioData._();

  // =======================================================================
  // Identity
  // =======================================================================

  static const String name = 'Arun Suman';
  static const String firstName = 'Arun';
  static const String role = 'Flutter Developer';
  static const String heroGreeting = "Hi, I'm Arun Suman";
  static const String heroHeadline =
      'Flutter Developer | Building Scalable & Beautiful Mobile Applications';
  static const String availabilityLabel = 'Open to work';
  static const String preferredRoles =
      'Flutter Developer / Mobile App Developer';
  static const String location = 'Kota, Rajasthan, India';
  static const String shortLocation = 'Kota, Rajasthan';

  /// Total time working with Flutter, including work before the current role.
  static const String yearsOfExperience = '2+';

  /// Time served so far in the current role at Sainiweb Solutions.
  static const String professionalExperience = '1.5';

  static const String email = 'arunsaini.apps@gmail.com';
  static const String phone = '+91 8209184844';

  /// Digits-only form used to build the `tel:` URI.
  static const String phoneDialable = '+918209184844';

  /// Public profile URLs. Leave a value empty to hide its button entirely
  /// rather than render a dead link.
  static const String linkedInUrl =
      'https://www.linkedin.com/in/arun-suman-91272b317/';

  /// Not published yet — the GitHub button stays hidden until this is set.
  static const String githubUrl = '';

  /// Employer website, linked from the experience timeline.
  static const String companyUrl = 'https://sainiwebsolutions.com/';

  /// Play Store listing URLs, keyed by project name.
  static const String _playStore =
      'https://play.google.com/store/apps/details?id=';

  static const Map<String, String> playStoreUrls = <String, String>{
    'AstroOne': '${_playStore}com.astroone.customer',
    'Astro Saath': '${_playStore}com.astrosaath.app',
    'AstroLove': '${_playStore}com.astrolove.horoscope',
    'Mobix': '${_playStore}com.sainiweb.appbuilder',
    'Mobix Commerce': '${_playStore}com.sainiweb.mobix.commerce',
    'Mobix WP': '${_playStore}com.sainiweb.mobix.wp',
    'Astro Saath for Astrologer': '${_playStore}com.astrosaath.astrologer',
    'Chokidaar HRM': '${_playStore}com.sainiweb.chokidaar.hrm',
    'Disposable24x7': '${_playStore}com.disposable24x7.customer',
    'Disposable24x7 Driver': '${_playStore}com.disposable24x7.driver',
  };

  /// Headshot used by the About card and the live phone demo.
  static const String avatarAsset = 'assets/images/arun-avatar.jpg';
  static const String portraitAsset = 'assets/images/arun-profile.jpg';

  /// Apps currently live on Google Play — the number every headline quotes.
  static int get playStoreAppCount => playStoreUrls.length;

  /// Résumé shipped from `assets/resume/`. Replace the placeholder file with
  /// the real PDF, keeping the same filename.
  static const String resumeAssetPath = 'assets/resume/Arun_Suman_Flutter_Developer_CV.pdf';
  static const String resumeFileName = 'Arun_Suman_Flutter_Developer_CV.pdf';

  // =======================================================================
  // Navigation
  // =======================================================================

  static const List<NavItem> navItems = <NavItem>[
    NavItem(label: 'Home', id: 'home'),
    NavItem(label: 'About', id: 'about'),
    NavItem(label: 'Skills', id: 'skills'),
    NavItem(label: 'Experience', id: 'experience'),
    NavItem(label: 'Projects', id: 'projects'),
    NavItem(label: 'Services', id: 'services'),
    NavItem(label: 'Education', id: 'education'),
    NavItem(label: 'Contact', id: 'contact'),
  ];

  // =======================================================================
  // Hero + About
  // =======================================================================

  static const List<String> heroRotatingTitles = <String>[
    'Flutter Developer',
    'Mobile App Developer',
    'Cross-Platform Engineer',
    'Firebase & API Specialist',
    'Client-Facing Developer',
    'AI-Assisted Engineer',
  ];

  static const String heroSummary =
      'I build and ship cross-platform mobile apps with Flutter — 10 apps live '
      'on Google Play with 100,000+ combined downloads. I work directly with '
      'clients from the first call to launch, back the app with Firebase or '
      'Node.js APIs, and use AI tools like Claude to deliver faster without '
      'cutting corners.';

  static const List<String> aboutParagraphs = <String>[
    'I am a Flutter Developer based in Kota, Rajasthan, with hands-on '
        'experience building and shipping production cross-platform mobile '
        'applications for both Android and iOS. My work spans real-time '
        'astrology consultation platforms and no-code e-commerce app builders '
        'that are used by real merchants every day.',
    'Day to day I work across the whole feature: Firebase Authentication and '
        'Firestore real-time syncing on the backend, REST and GraphQL API '
        'integration with proper caching and error handling in the middle, and '
        'clean, responsive Flutter UI on top. I have implemented complete '
        'payment flows with Razorpay and Cashfree — including subscription '
        'billing, automated refunds and webhook handling.',
    'I care about performance and maintainability in equal measure: on my '
        'current product suite I cut load times by 40% while holding a smooth '
        '60fps UI. I also own the release side — Play Store deployments, '
        'release tracks, staged updates and app store optimisation.',
    'I work directly with clients. I run requirement calls and progress '
        'meetings, demo builds as they come together and turn feedback into '
        'clear tasks, so nobody is surprised on launch day. Clients get '
        'straight answers in plain language, and that is a big part of why '
        'they stay happy with the work.',
    'I am comfortable on the backend too: Node.js REST APIs alongside '
        'Firebase. AI tools are part of my daily workflow — Claude AI, '
        'ChatGPT, GitHub Copilot and Cursor help me prototype, debug and '
        'review faster, and every line still gets reviewed by me before it '
        'ships.',
  ];

  /// Quick-facts grid in the About section.
  static const Map<String, String> aboutFacts = <String, String>{
    'Name': name,
    'Role': role,
    'Experience': '$yearsOfExperience Years with Flutter',
    'Professional': '$professionalExperience Years — Sainiweb Solutions',
    'Education': 'BCA — University of Kota',
    'Location': location,
    'Strengths': 'Client communication & meetings',
    'AI tools': 'Claude AI, ChatGPT, Copilot, Cursor',
    'Languages': 'English, Hindi',
    'Open to work': 'Yes — $preferredRoles',
    'Email': email,
  };

  static const List<StatItem> stats = <StatItem>[
    StatItem(
      value: 20,
      suffix: '+',
      label: 'Projects Completed',
      icon: Icons.workspace_premium_outlined,
    ),
    StatItem(
      value: 10,
      label: 'Apps on Play Store',
      icon: Icons.shop_outlined,
    ),
    StatItem(
      value: 100,
      suffix: 'K+',
      label: 'Combined Downloads',
      icon: Icons.download_outlined,
    ),
    StatItem(
      value: 2,
      suffix: '+',
      label: 'Years Experience',
      icon: Icons.timeline_outlined,
    ),
  ];

  // =======================================================================
  // Skills
  // =======================================================================

  static const List<SkillGroup> skillGroups = <SkillGroup>[
    SkillGroup(
      title: 'Core',
      skills: <Skill>[
        Skill(
          name: 'Flutter',
          logo: 'assets/logos/flutter.svg',
          icon: Icons.flutter_dash,
          color: AppColors.brand,
          note: 'Cross-platform iOS & Android from one codebase',
          isFeatured: true,
        ),
        Skill(
          name: 'Dart',
          logo: 'assets/logos/dart.svg',
          icon: Icons.code_rounded,
          color: AppColors.brandAccent,
          note: 'Production experience across every shipped app',
          isFeatured: true,
        ),
      ],
    ),
    SkillGroup(
      title: 'State Management',
      skills: <Skill>[
        Skill(
          name: 'GetX',
          logo: 'assets/logos/getx.svg',
          icon: Icons.bolt_rounded,
          color: Color(0xFF8B5CF6),
        ),
        Skill(
          name: 'Provider',
          icon: Icons.account_tree_outlined,
          color: Color(0xFFA855F7),
        ),
        Skill(
          name: 'Riverpod',
          icon: Icons.water_drop_outlined,
          color: Color(0xFF14B8A6),
        ),
      ],
    ),
    SkillGroup(
      title: 'Backend & Data',
      skills: <Skill>[
        Skill(
          name: 'Firebase Auth',
          logo: 'assets/logos/firebase.svg',
          icon: Icons.lock_outline_rounded,
          color: Color(0xFFFFA000),
        ),
        Skill(
          name: 'Firestore',
          logo: 'assets/logos/firebase.svg',
          icon: Icons.storage_rounded,
          color: Color(0xFFF57C00),
        ),
        Skill(
          name: 'REST APIs',
          icon: Icons.api_rounded,
          color: Color(0xFF10B981),
        ),
        Skill(
          name: 'GraphQL',
          logo: 'assets/logos/graphql.svg',
          icon: Icons.share_outlined,
          color: Color(0xFFE535AB),
        ),
        Skill(
          name: 'Dio',
          icon: Icons.swap_horiz_rounded,
          color: Color(0xFF14B8A6),
        ),
        Skill(
          name: 'Node.js',
          logo: 'assets/logos/nodedotjs.svg',
          icon: Icons.dns_outlined,
          color: Color(0xFF5FA04E),
          note: 'REST APIs and backend services',
        ),
      ],
    ),
    SkillGroup(
      title: 'AI-Assisted Development',
      skills: <Skill>[
        Skill(
          name: 'Claude AI',
          logo: 'assets/logos/claude.svg',
          icon: Icons.auto_awesome_outlined,
          color: Color(0xFFD97757),
          note: 'Daily pair-programmer for building, debugging & review',
        ),
        Skill(
          name: 'ChatGPT',
          icon: Icons.chat_outlined,
          color: Color(0xFF10A37F),
        ),
        Skill(
          name: 'GitHub Copilot',
          logo: 'assets/logos/githubcopilot.svg',
          icon: Icons.smart_toy_outlined,
          color: Color(0xFF8957E5),
        ),
        Skill(
          name: 'Cursor',
          logo: 'assets/logos/cursor.svg',
          icon: Icons.edit_note_rounded,
          color: Color(0xFF64748B),
        ),
      ],
    ),
    SkillGroup(
      title: 'Client-Facing',
      skills: <Skill>[
        Skill(
          name: 'Client Communication',
          icon: Icons.forum_outlined,
          color: Color(0xFFEC4899),
          note: 'Clear updates in plain language',
        ),
        Skill(
          name: 'Client Meetings',
          icon: Icons.video_call_outlined,
          color: Color(0xFF6366F1),
        ),
        Skill(
          name: 'Requirement Gathering',
          icon: Icons.checklist_rounded,
          color: Color(0xFF22C55E),
        ),
      ],
    ),
    SkillGroup(
      title: 'Payments',
      skills: <Skill>[
        Skill(
          name: 'Payment Gateways',
          icon: Icons.payments_outlined,
          color: Color(0xFF4F46E5),
          note: 'Subscription billing, automated refunds & webhooks',
        ),
      ],
    ),
    SkillGroup(
      title: 'Platforms & Integrations',
      skills: <Skill>[
        Skill(
          name: 'Google Maps API',
          logo: 'assets/logos/googlemaps.svg',
          icon: Icons.map_outlined,
          color: Color(0xFF34A853),
        ),
        Skill(
          name: 'Shopify',
          logo: 'assets/logos/shopify.svg',
          icon: Icons.shopping_bag_outlined,
          color: Color(0xFF7AB55C),
        ),
        Skill(
          name: 'BigCommerce',
          logo: 'assets/logos/bigcommerce.svg',
          icon: Icons.store_mall_directory_outlined,
          color: Color(0xFF34313F),
        ),
        Skill(
          name: 'WooCommerce',
          logo: 'assets/logos/woocommerce.svg',
          icon: Icons.shopping_cart_outlined,
          color: Color(0xFF96588A),
        ),
      ],
    ),
    SkillGroup(
      title: 'Tooling',
      skills: <Skill>[
        Skill(
          name: 'Git',
          logo: 'assets/logos/git.svg',
          icon: Icons.commit_rounded,
          color: Color(0xFFF05032),
        ),
        Skill(
          name: 'GitHub',
          logo: 'assets/logos/github.svg',
          icon: Icons.merge_type_rounded,
          color: Color(0xFF6E7681),
        ),
        Skill(
          name: 'Postman',
          logo: 'assets/logos/postman.svg',
          icon: Icons.send_outlined,
          color: Color(0xFFFF6C37),
        ),
        Skill(
          name: 'Figma',
          logo: 'assets/logos/figma.svg',
          icon: Icons.design_services_outlined,
          color: Color(0xFFA259FF),
        ),
      ],
    ),
  ];

  /// Capabilities that belong in the stack but do not each warrant a tile of
  /// their own. Rendered in the bento's trailing tile, which also lets that
  /// tile absorb whatever space is left in the final row.
  static const List<String> additionalSkills = <String>[
    'Crashlytics',
    'FCM Push Notifications',
    'Cloud Storage',
    'Realtime DB',
    'Google Sign-In',
    'Apple Sign-In',
    'Facebook Login',
    'Deep Linking',
    'In-App Purchases',
    'CI/CD',
    'Play Store & ASO',
  ];

  /// Flat list used by the marquee / compact chip rail.
  static List<Skill> get allSkills =>
      skillGroups.expand((SkillGroup g) => g.skills).toList(growable: false);

  /// Looks a skill up by name.
  ///
  /// Callers used to index into [skillGroups] by position, which quietly
  /// pointed at a different technology every time the groups were reordered.
  static Skill skillNamed(String name) => allSkills.firstWhere(
        (Skill s) => s.name == name,
        orElse: () => throw ArgumentError('No skill named "$name"'),
      );

  /// The handful of technologies surfaced as chips under the hero visual.
  static List<Skill> get heroSkillChips => <String>[
        'Flutter',
        'Dart',
        'Firestore',
        'Node.js',
        'Claude AI',
      ].map(skillNamed).toList(growable: false);

  /// Every skill paired with the group it belongs to, in display order.
  ///
  /// The skills bento lays all technologies out in one continuous grid rather
  /// than one block per group, so it needs the category alongside each skill
  /// instead of nested under it.
  static List<({Skill skill, String category})> get skillsWithCategory =>
      skillGroups
          .expand((SkillGroup g) => g.skills
              .map((Skill s) => (skill: s, category: g.title)))
          .toList(growable: false);

  // =======================================================================
  // Experience
  // =======================================================================

  static const List<ExperienceItem> experience = <ExperienceItem>[
    ExperienceItem(
      role: 'Flutter Developer',
      company: 'Sainiweb Solutions Pvt. Ltd.',
      companyUrl: companyUrl,
      period: 'Feb 2025 – Present · 1.5 years',
      location: 'Kota, Rajasthan',
      isCurrent: true,
      highlights: <String>[
        'Developed real-time astrology and e-commerce mobile applications now '
            'serving 100,000+ active users.',
        'Built Flutter applications with Firebase Authentication, Firestore '
            'real-time data syncing, and admin panel integration.',
        'Integrated VedicAstroAPI for horoscope data, kundli generation, and '
            'real-time astrologer chat and call support.',
        'Implemented complete payment flows using Razorpay and Cashfree, '
            'including subscription billing, automated refunds, and webhook '
            'handling.',
        'Built location-aware features using Google Maps API with astrologer '
            'discovery and geofencing.',
        'Developed e-commerce mobile applications integrating Shopify, '
            'BigCommerce, WooCommerce, and WordPress REST APIs.',
        'Optimized app performance, achieving a 40% reduction in load times '
            'while maintaining smooth 60fps UI.',
        'Managed Google Play Store deployments, release tracks, app updates, '
            'and app store optimization (ASO).',
        'Worked directly with clients through requirement calls, progress '
            'meetings and build demos, turning feedback into clear tasks and '
            'keeping every client informed from kickoff to launch.',
        'Used AI tools (Claude AI, ChatGPT, GitHub Copilot, Cursor) every '
            'day to speed up building, debugging and code review, with every '
            'change reviewed before release.',
      ],
    ),
  ];

  // =======================================================================
  // Projects
  // =======================================================================

  /// Builds the Play Store link for a project from [playStoreUrls].
  static ProjectLink _playLink(String project) => ProjectLink(
        label: 'Play Store',
        url: playStoreUrls[project] ?? '',
        icon: Icons.shop_outlined,
      );

  static List<Project> get projects => <Project>[
        Project(
          name: 'AstroOne',
          tagline: 'Talk to Astrologer — Consultation Platform',
          metric: '100,000+ Downloads',
          icon: Icons.chat_bubble_outline_rounded,
          accent: const Color(0xFFF59E0B),
          links: <ProjectLink>[_playLink('AstroOne')],
          showcaseStyle: ShowcaseStyle.poster,
          screenshots: const <String>[
            'assets/images/astroone-5.jpg',
            'assets/images/astroone-1.jpg',
            'assets/images/astroone-2.jpg',
            'assets/images/astroone-4.jpg',
            'assets/images/astroone-3.jpg',
          ],
          description:
              'Full-featured astrology platform with live consultation, kundli '
              'generation, daily horoscope and an astrologer directory — '
              'including real-time chat and calling.',
          technologies: <String>[
            'Flutter',
            'Dart',
            'Firebase',
            'WebRTC',
            'Payment Gateways',
            'REST API',
          ],
          features: <String>[
            'Real-time chat & call with astrologers (Firebase + WebRTC)',
            'Per-minute billing with subscription and refund support',
            'Astrologer directory with profiles, ratings and availability',
            'Kundli generation, match-making and daily horoscope',
          ],
        ),
        Project(
          name: 'Disposable24x7',
          tagline: 'Quick-Commerce App for Disposable Supplies',
          metric: 'New · Live on Play Store',
          icon: Icons.shopping_cart_checkout_rounded,
          accent: const Color(0xFF22A447),
          links: <ProjectLink>[
            _playLink('Disposable24x7'),
            const ProjectLink(
              label: 'disposable24x7.com',
              url: 'https://disposable24x7.com/',
              icon: Icons.public_outlined,
            ),
          ],
          showcaseStyle: ShowcaseStyle.poster,
          screenshots: const <String>[
            'assets/images/disposable-2.jpg',
            'assets/images/disposable-1.jpg',
          ],
          description:
              'Order disposable essentials — cups, plates, containers and '
              'packaging — for shops, caterers and homes in Kota, delivered in '
              'minutes. One of three connected apps (customer, delivery '
              'partner and admin) sharing a single REST backend.',
          technologies: <String>[
            'Flutter',
            'Dart',
            'Google Maps API',
            'REST API',
            'FCM',
          ],
          features: <String>[
            '+91 OTP login, category browsing, smart cart & quick checkout',
            'Google Maps address picker with search and pin-drop',
            'Live order tracking with rider location, ETA, call & chat',
            'Push notifications and in-app updates',
          ],
        ),
        Project(
          name: 'Disposable24x7 Driver',
          tagline: 'Delivery Partner App',
          metric: 'New · Live on Play Store',
          icon: Icons.delivery_dining_outlined,
          accent: const Color(0xFF16A34A),
          links: <ProjectLink>[_playLink('Disposable24x7 Driver')],
          showcaseStyle: ShowcaseStyle.poster,
          screenshots: const <String>[
            'assets/images/disposable-driver-1.jpg',
            'assets/images/disposable-driver-2.jpg',
            'assets/images/disposable-driver-3.jpg',
            'assets/images/disposable-driver-4.jpg',
          ],
          description:
              'The rider side of Disposable24x7: accept orders, navigate to '
              'the store and the customer, collect cash and prove delivery — '
              'built for one-handed use outdoors, on patchy networks.',
          technologies: <String>[
            'Flutter',
            'Dart',
            'Google Maps API',
            'Background Location',
            'REST API',
          ],
          features: <String>[
            'Accept or decline new orders within 30 seconds',
            'Background location via a foreground service, with an offline '
                'queue that syncs when the network returns',
            'Delivery proof with OTP and photo; COD summary',
            'Earnings, wallet and KYC in one place',
          ],
        ),
        Project(
          name: 'Astro Saath',
          tagline: 'Real-time Astrology Consultation App',
          metric: '10,000+ Downloads',
          icon: Icons.auto_awesome_outlined,
          accent: const Color(0xFF7C5CFF),
          links: <ProjectLink>[_playLink('Astro Saath')],
          showcaseStyle: ShowcaseStyle.poster,
          screenshots: const <String>[
            'assets/images/astro-saath-2.jpg',
            'assets/images/astro-saath-3.jpg',
            'assets/images/astro-saath-1.jpg',
            'assets/images/astro-saath-4.jpg',
            'assets/images/astro-saath-5.jpg',
          ],
          description:
              'Vedic astrology app with live astrologer chat and call, '
              'personalised birth chart analysis, match-making and pooja '
              'booking — plus location-based astrologer search.',
          technologies: <String>[
            'Flutter',
            'Dart',
            'Firebase',
            'VedicAstroAPI',
            'Google Maps API',
            'REST API',
          ],
          features: <String>[
            'Live astrologer directory with chat & call',
            'Personalised birth chart (kundli) analysis',
            'Pooja booking and astrology services catalogue',
            'Location-based astrologer search & discovery',
          ],
        ),
        Project(
          name: 'Astro Saath for Astrologer',
          tagline: 'Astrologer Companion & Earnings App',
          metric: 'Live on Play Store',
          icon: Icons.support_agent_outlined,
          accent: const Color(0xFFF97316),
          links: <ProjectLink>[_playLink('Astro Saath for Astrologer')],
          showcaseStyle: ShowcaseStyle.deviceFrame,
          screenshots: const <String>[
            'assets/images/astro-saath-astrologer-1.png',
            'assets/images/astro-saath-astrologer-2.png',
          ],
          description:
              'The astrologer-side companion to Astro Saath: consultants '
              'manage their availability, take chat, call and video requests, '
              'and track per-minute earnings from one dashboard.',
          technologies: <String>[
            'Flutter',
            'Dart',
            'Firebase',
            'REST API',
            'Payment Gateways',
          ],
          features: <String>[
            'Availability toggles for chat, call & video with per-minute rates',
            'Live request queue, chat history and predefined replies',
            'Earnings dashboard with wallet and payout tracking',
            'Kundli services, orders, blogs and follower management',
          ],
        ),
        Project(
          name: 'Mobix',
          tagline: 'Shopify Mobile App Builder',
          metric: '34+ Active Merchants',
          icon: Icons.shopping_bag_outlined,
          accent: const Color(0xFF7AB55C),
          links: <ProjectLink>[
            _playLink('Mobix'),
            const ProjectLink(
              label: 'Shopify App Store',
              url: 'https://apps.shopify.com/mobix-mobile-app-builder',
              icon: Icons.storefront_outlined,
            ),
          ],
          showcaseStyle: ShowcaseStyle.poster,
          coverAsset: 'assets/images/mobix-2.jpg',
          screenshots: const <String>[
            'assets/images/mobix-1.jpg',
            'assets/images/mobix-5.jpg',
            'assets/images/mobix-2.jpg',
            'assets/images/mobix-3.jpg',
          ],
          description:
              'No-code Flutter app builder that lets Shopify merchants turn '
              'their store into a mobile app — a drag-and-drop visual editor '
              'on the web, with real-time product catalog and order syncing '
              'into the published app.',
          technologies: <String>[
            'Flutter',
            'Dart',
            'Shopify REST API',
            'Shopify GraphQL',
            'Firebase',
          ],
          features: <String>[
            'Drag-and-drop visual app builder — no code required',
            'Shopify REST & GraphQL catalog integration',
            'Real-time product and order syncing',
            'Store preview by access code before publishing',
          ],
        ),
        Project(
          name: 'Mobix WP',
          tagline: 'WordPress Website to Mobile App Converter',
          metric: 'Live Production Platform',
          icon: Icons.language_outlined,
          accent: const Color(0xFF21759B),
          links: <ProjectLink>[
            _playLink('Mobix WP'),
            const ProjectLink(
              label: 'mobixwp.com',
              url: 'https://mobixwp.com/',
              icon: Icons.public_outlined,
            ),
            const ProjectLink(
              label: 'WordPress Plugin',
              url: 'https://wordpress.org/plugins/mobix-app-builder/',
              icon: Icons.extension_outlined,
            ),
          ],
          showcaseStyle: ShowcaseStyle.poster,
          coverAsset: 'assets/images/mobix-wp-2.jpg',
          screenshots: const <String>[
            'assets/images/mobix-wp-1.jpg',
            'assets/images/mobix-wp-3.jpg',
            'assets/images/mobix-wp-2.jpg',
            'assets/images/mobix-wp-4.jpg',
            'assets/images/mobix-wp-5.jpg',
          ],
          description:
              'WordPress-to-app converter shipped as a WordPress plugin: '
              'merchants build a branded mobile app from their existing '
              'WordPress or WooCommerce store, with multiple payment gateways '
              'wired in.',
          technologies: <String>[
            'Flutter',
            'Dart',
            'WooCommerce REST API',
            'WordPress REST API',
            'Payment Gateways',
          ],
          features: <String>[
            'Published WordPress plugin with in-dashboard app builder',
            'WooCommerce & WordPress REST API integration',
            'Multiple payment gateway support',
            'Configurable branding and catalog syncing per merchant',
          ],
        ),
        Project(
          name: 'Mobix Commerce',
          tagline: 'BigCommerce App Builder',
          metric: 'Live Production Platform',
          icon: Icons.storefront_outlined,
          accent: const Color(0xFF8B5CF6),
          links: <ProjectLink>[_playLink('Mobix Commerce')],
          showcaseStyle: ShowcaseStyle.poster,
          screenshots: const <String>[
            'assets/images/mobix-commerce-1.jpg',
            'assets/images/mobix-commerce-3.jpg',
            'assets/images/mobix-commerce-2.jpg',
          ],
          description:
              'BigCommerce-to-app converter platform that lets merchants ship '
              'a branded mobile storefront, with BigCommerce API and payment '
              'gateway integrations built in.',
          technologies: <String>[
            'Flutter',
            'Dart',
            'BigCommerce API',
            'REST API',
            'Payment Gateways',
          ],
          features: <String>[
            'BigCommerce API catalog & order integration',
            'Built-in payment gateway checkout',
            'Merchant-configurable storefront',
            'Production release management',
          ],
        ),
        Project(
          name: 'Chokidaar HRM',
          tagline: 'Security Workforce Management App',
          metric: 'Live on Play Store',
          icon: Icons.badge_outlined,
          accent: const Color(0xFF6D28D9),
          links: <ProjectLink>[_playLink('Chokidaar HRM')],
          showcaseStyle: ShowcaseStyle.poster,
          screenshots: const <String>[
            'assets/images/chokidaar-1.jpg',
            'assets/images/chokidaar-2.jpg',
            'assets/images/chokidaar-3.jpg',
            'assets/images/chokidaar-4.jpg',
          ],
          description:
              'HRM application built for managing a security workforce — '
              'attendance, staff records and day-to-day workforce operations '
              'from a single mobile app.',
          technologies: <String>[
            'Flutter',
            'Dart',
            'REST API',
          ],
          features: <String>[
            'Daily, present-register and manual attendance views',
            'Mine-punch attendance capture',
            'Workforce and staff record management',
            'Mobile-first HRM operations',
          ],
        ),
        Project(
          name: 'AstroLove',
          tagline: 'Kundli & Horoscope',
          metric: '1,000+ Downloads',
          icon: Icons.favorite_outline_rounded,
          accent: const Color(0xFFF5A524),
          links: <ProjectLink>[_playLink('AstroLove')],
          showcaseStyle: ShowcaseStyle.poster,
          screenshots: const <String>[
            'assets/images/astrolove-1.jpg',
            'assets/images/astrolove-2.jpg',
            'assets/images/astrolove-3.jpg',
            'assets/images/astrolove-4.jpg',
            'assets/images/astrolove-5.jpg',
          ],
          description:
              'Kundli and horoscope app with a directory of 1,000+ verified '
              'astrologers — chat, voice and video consultation, filtered by '
              'the language the reader prefers, alongside kundli matching and '
              'compatibility reports.',
          technologies: <String>[
            'Flutter',
            'Dart',
            'Firebase',
            'REST API',
            'Payment Gateways',
          ],
          features: <String>[
            'Directory of 1,000+ verified astrologers with ratings',
            'Chat, voice and video consultation with per-minute rates',
            'Astrologer filtering by spoken language',
            'Kundli matching, compatibility analysis and horoscope reports',
          ],
        ),
      ];

  // =======================================================================
  // Services
  // =======================================================================

  static const List<ServiceItem> services = <ServiceItem>[
    ServiceItem(
      title: 'Cross-Platform App Development',
      illustration: 'assets/illustrations/svc-cross-platform.svg',
      icon: Icons.phone_iphone_rounded,
      description:
          'End-to-end Flutter apps that ship to both Android and iOS from a '
          'single, maintainable codebase.',
      deliverables: <String>[
        'Responsive Flutter UI',
        'GetX / Provider / Riverpod / Bloc',
        'Smooth 60fps interactions',
      ],
    ),
    ServiceItem(
      title: 'Firebase Backend Integration',
      illustration: 'assets/illustrations/svc-firebase.svg',
      icon: Icons.cloud_outlined,
      description:
          'Authentication, real-time data and messaging wired into your app '
          'with Firebase as the backend.',
      deliverables: <String>[
        'Auth, Firestore & Realtime DB',
        'Cloud Storage & FCM push',
        'Crashlytics monitoring',
      ],
    ),
    ServiceItem(
      title: 'Payment Gateway Integration',
      illustration: 'assets/illustrations/svc-payments.svg',
      icon: Icons.credit_card_rounded,
      description:
          'Complete payment flows — not just a checkout screen — including the '
          'subscription, refund and webhook plumbing behind them.',
      deliverables: <String>[
        'Razorpay & Cashfree',
        'Subscriptions & automated refunds',
        'Webhook handling',
      ],
    ),
    ServiceItem(
      title: 'E-Commerce App Development',
      illustration: 'assets/illustrations/svc-ecommerce.svg',
      icon: Icons.storefront_outlined,
      description:
          'Storefront apps on top of the platform you already sell on, with '
          'live catalog and order syncing.',
      deliverables: <String>[
        'Shopify REST & GraphQL',
        'BigCommerce & WooCommerce',
        'WordPress REST API',
      ],
    ),
    ServiceItem(
      title: 'API Design & Integration',
      illustration: 'assets/illustrations/svc-api.svg',
      icon: Icons.api_rounded,
      description:
          'REST and GraphQL integration done properly — with caching, retries '
          'and error states that users never have to think about.',
      deliverables: <String>[
        'REST & GraphQL integration',
        'Node.js REST APIs',
        'Caching & error handling',
      ],
    ),
    ServiceItem(
      title: 'Play Store Release & ASO',
      illustration: 'assets/illustrations/svc-playstore.svg',
      icon: Icons.rocket_launch_outlined,
      description:
          'Getting the app out the door and keeping it there — releases, '
          'staged rollouts and store optimisation.',
      deliverables: <String>[
        'Play Store publishing',
        'Release tracks & staged updates',
        'App store optimisation (ASO)',
      ],
    ),
  ];

  // =======================================================================
  // Why hire me
  // =======================================================================

  static const List<ValueProp> valueProps = <ValueProp>[
    ValueProp(
      title: 'Shipped, not just built',
      visual: ValueVisual.shipped,
      icon: Icons.verified_outlined,
      description:
          '10 apps published and maintained on the Google Play Store with a '
          'combined 100,000+ downloads — real users, real releases, real '
          'production bugs fixed.',
    ),
    ValueProp(
      title: 'Clients enjoy working with me',
      visual: ValueVisual.clients,
      icon: Icons.handshake_outlined,
      description:
          'I join client calls, run meetings and demo progress myself. '
          'Clear updates, honest timelines and no jargon keep clients informed '
          'and happy.',
    ),
    ValueProp(
      title: 'AI-accelerated, human-reviewed',
      visual: ValueVisual.ai,
      icon: Icons.auto_awesome_outlined,
      description:
          'Claude AI, ChatGPT, Copilot and Cursor are part of my daily '
          'workflow. I ship faster, and I review every change before it '
          'goes out.',
    ),
    ValueProp(
      title: 'Payments are not a black box',
      visual: ValueVisual.payments,
      icon: Icons.lock_outline_rounded,
      description:
          'Hands-on with Razorpay, Cashfree, Stripe, PayU, PayTM and CCAvenue '
          'including subscription billing, automated refunds and webhooks.',
    ),
    ValueProp(
      title: 'Performance-minded',
      visual: ValueVisual.performance,
      icon: Icons.speed_rounded,
      description:
          'Cut load times by 40% on a live product suite while holding a '
          'smooth 60fps UI — measured, not assumed.',
    ),
    ValueProp(
      title: 'Full feature ownership',
      visual: ValueVisual.ownership,
      icon: Icons.layers_outlined,
      description:
          'Comfortable across the whole stack a feature touches: Firebase or '
          'Node.js backend, REST/GraphQL APIs, state management and the UI, '
          'in clean, reviewed Dart.',
    ),
  ];

  // =======================================================================
  // How I work with clients
  // =======================================================================

  static const List<ProcessStep> processSteps = <ProcessStep>[
    ProcessStep(
      title: 'Client meetings',
      icon: Icons.groups_2_outlined,
      illustration: 'assets/illustrations/client-meeting.svg',
      tint: Color(0xFFE11D48),
      description:
          'I run discovery calls and regular client meetings myself: the '
          'right questions up front, answers in plain language and written '
          'next steps after every call.',
    ),
    ProcessStep(
      title: 'Plan & lead the team',
      icon: Icons.view_kanban_outlined,
      illustration: 'assets/illustrations/team-lead.svg',
      tint: Color(0xFFF59E0B),
      description:
          'I break the scope into a sprint board, coordinate design, backend '
          'and QA, and keep everyone moving toward one clear deadline.',
    ),
    ProcessStep(
      title: 'Build smarter with AI',
      icon: Icons.auto_awesome_outlined,
      illustration: 'assets/illustrations/ai-workflow.svg',
      tint: Color(0xFFF97316),
      description:
          'Claude AI, ChatGPT, Copilot and Cursor speed up building, '
          'debugging and reviews. I still review every line before it ships.',
    ),
    ProcessStep(
      title: 'Launch & happy clients',
      icon: Icons.rocket_launch_outlined,
      illustration: 'assets/illustrations/happy-launch.svg',
      tint: Color(0xFF10B981),
      description:
          'Play Store release, monitoring and quick fixes after launch. '
          'Clients see the result on their own phone, and they are happy '
          'with it.',
    ),
  ];

  // =======================================================================
  // Education
  // =======================================================================

  static const List<EducationItem> education = <EducationItem>[
    EducationItem(
      degree: 'Bachelor of Computer Applications (BCA)',
      institution: 'University of Kota',
      period: '2023 – 2025',
      description:
          'Computer applications degree covering programming fundamentals, '
          'data structures, databases and software engineering — studied '
          'alongside professional Flutter development work.',
    ),
  ];

  /// Subjects covered by the degree, shown as tags.
  static const List<String> degreeSubjects = <String>[
    'Programming fundamentals',
    'Data structures',
    'Databases',
    'Software engineering',
  ];

  /// Real milestones only, in order, for the Education timeline.
  static const List<Milestone> learningJourney = <Milestone>[
    Milestone(
      when: '2023',
      title: 'Started BCA',
      detail: 'University of Kota',
      icon: Icons.school_outlined,
    ),
    Milestone(
      when: 'Feb 2025',
      title: 'Flutter Developer',
      detail: 'Joined Sainiweb Solutions',
      icon: Icons.work_outline_rounded,
    ),
    Milestone(
      when: '2025',
      title: 'Graduated',
      detail: 'BCA, alongside full-time work',
      icon: Icons.workspace_premium_outlined,
    ),
    Milestone(
      when: 'Today',
      title: '10 apps live',
      detail: 'Google Play, Shopify & WordPress',
      icon: Icons.rocket_launch_outlined,
    ),
  ];

  /// What was learned on the job, beyond the degree.
  static const List<String> learnedOnTheJob = <String>[
    'Node.js REST APIs',
    'AI-assisted development',
    'Payments & webhooks',
    'Play Store releases',
    'Client communication',
  ];

  // =======================================================================
  // Contact
  // =======================================================================

  static List<ContactChannel> get contactChannels => <ContactChannel>[
        const ContactChannel(
          label: 'Email',
          value: email,
          icon: Icons.alternate_email_rounded,
          url: 'mailto:$email',
        ),
        const ContactChannel(
          label: 'Phone',
          value: phone,
          icon: Icons.phone_outlined,
          url: 'tel:$phoneDialable',
        ),
        const ContactChannel(
          label: 'LinkedIn',
          value: 'Connect on LinkedIn',
          icon: Icons.business_center_outlined,
          url: linkedInUrl,
        ),
        const ContactChannel(
          label: 'GitHub',
          value: 'View GitHub profile',
          icon: Icons.code_rounded,
          url: githubUrl,
        ),
        const ContactChannel(
          label: 'Location',
          value: location,
          icon: Icons.place_outlined,
        ),
      ];

  static const String contactPitch =
      'I am currently open to Flutter Developer and Mobile App Developer '
      'roles. If you have a role, a product idea, or an app that needs '
      'shipping, my inbox is open and I am happy to jump on a call.';

  // =======================================================================
  // Live phone demo (hero)
  // =======================================================================

  static const String phoneDemoCaption =
      'This phone is a live Flutter app. Tap, swipe and explore.';

  static const String phoneAboutBlurb =
      'I build Flutter apps end to end and work with clients directly, '
      'from the first call to the Play Store launch.';

  /// Short résumé lines sized for the phone screen.
  static const List<String> phoneResumeHighlights = <String>[
    '10 apps shipped to Google Play',
    '100K+ users on astrology & e-commerce apps',
    'Payments, subscriptions, refunds & webhooks',
    'Client calls, meetings & weekly demos',
    '40% faster load times at a smooth 60fps',
  ];

  /// Messages "Arun" sends in the phone's chat screen, in order.
  static const List<String> phoneChatMessages = <String>[
    "Hi! I'm Arun, a Flutter developer from Kota.",
    "I've shipped 10 apps on Google Play with 100K+ downloads.",
    'I talk to clients directly: calls, meetings and demos. My clients '
        'stay happy.',
    'I also build Node.js APIs and use Claude AI and other AI tools daily '
        'to ship faster.',
    'Want to build something together?',
  ];

  static const String footerNote =
      'Designed & built from scratch with Flutter Web and Dart.';
}
