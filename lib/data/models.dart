import 'package:flutter/material.dart';

/// A single technology shown in the Skills section.
class Skill {
  const Skill({
    required this.name,
    required this.icon,
    required this.color,
    this.note,
    this.isFeatured = false,
    this.logo,
  });

  final String name;
  final IconData icon;

  /// Brand logo in `assets/logos/` (Simple Icons, CC0). Drawn tinted with
  /// [color]; [icon] is the fallback for skills without a logo.
  final String? logo;

  /// Featured skills get an enlarged tile in the bento grid. Reserved for the
  /// two the whole portfolio rests on.
  final bool isFeatured;

  /// Accent colour used for the icon chip; loosely mirrors each brand.
  final Color color;

  /// Optional one-line qualifier shown on hover / below the label.
  final String? note;
}

/// A named group of [Skill]s (e.g. "State Management").
class SkillGroup {
  const SkillGroup({required this.title, required this.skills});

  final String title;
  final List<Skill> skills;
}

/// One role in the Experience timeline.
class ExperienceItem {
  const ExperienceItem({
    required this.role,
    required this.company,
    required this.period,
    required this.location,
    required this.highlights,
    this.companyUrl,
    this.isCurrent = false,
  });

  final String role;
  final String company;

  /// Employer website. When null the company name renders as plain text.
  final String? companyUrl;
  final String period;
  final String location;
  final List<String> highlights;
  final bool isCurrent;

  bool get hasCompanyUrl => companyUrl != null && companyUrl!.isNotEmpty;
}

/// A portfolio project card.
class Project {
  const Project({
    required this.name,
    required this.tagline,
    required this.description,
    required this.technologies,
    required this.features,
    required this.accent,
    required this.icon,
    this.metric,
    this.links = const <ProjectLink>[],
    this.screenshots = const <String>[],
    this.showcaseStyle = ShowcaseStyle.deviceFrame,
    this.coverAsset,
  });

  final String name;

  /// Short category line shown under the name.
  final String tagline;

  final String description;
  final List<String> technologies;
  final List<String> features;

  /// Accent colour driving the generated mockup and card highlights.
  final Color accent;
  final IconData icon;

  /// Headline stat (downloads, merchants, status) when one is known.
  final String? metric;

  /// Every place this project can be seen — store listing, marketing site,
  /// plugin directory. The first entry is treated as the primary action.
  final List<ProjectLink> links;

  /// Real screenshots for the card's showcase area. When empty, a generated
  /// device mockup is drawn instead.
  final List<String> screenshots;

  /// How [screenshots] should be presented — see [ShowcaseStyle].
  final ShowcaseStyle showcaseStyle;

  /// Portrait image used where only one picture fits (the live phone demo).
  /// Defaults to the first screenshot; set it when that one is landscape.
  final String? coverAsset;

  bool get hasScreenshots => screenshots.isNotEmpty;

  String? get cover =>
      coverAsset ?? (screenshots.isEmpty ? null : screenshots.first);

  /// Primary destination — the first link, when there is one.
  ProjectLink? get primaryLink => links.isEmpty ? null : links.first;

  String? get liveUrl => primaryLink?.url;
  bool get hasLive => links.isNotEmpty;
}

/// One outbound destination for a project.
class ProjectLink {
  const ProjectLink({
    required this.label,
    required this.url,
    required this.icon,
  });

  final String label;
  final String url;
  final IconData icon;
}

/// How a project's screenshots are presented on its card.
enum ShowcaseStyle {
  /// Raw in-app screenshots, shown inside a drawn phone body.
  deviceFrame,

  /// Store marketing graphics, which already contain their own device mockup
  /// and branding. Framing these again would put a phone inside a phone, so
  /// they are shown as a free-standing poster instead.
  poster,
}

/// A service offered, shown in the Services section.
class ServiceItem {
  const ServiceItem({
    required this.title,
    required this.description,
    required this.icon,
    required this.deliverables,
    this.illustration,
  });

  final String title;
  final String description;
  final IconData icon;
  final List<String> deliverables;

  /// SVG scene in `assets/illustrations/` shown at the top of the card.
  final String? illustration;
}

/// A reason-to-hire card.
class ValueProp {
  const ValueProp({
    required this.title,
    required this.description,
    required this.icon,
    required this.visual,
  });

  final String title;
  final String description;
  final IconData icon;

  /// Which illustration the "Why hire me" bento draws for this reason.
  final ValueVisual visual;
}

/// The visual shown at the top of a "Why hire me" card.
enum ValueVisual { shipped, clients, ai, payments, performance, ownership }

/// One stage of the client engagement process.
class ProcessStep {
  const ProcessStep({
    required this.title,
    required this.description,
    required this.icon,
    required this.illustration,
    required this.tint,
  });

  final String title;
  final String description;
  final IconData icon;

  /// SVG scene in `assets/illustrations/` that shows the step at a glance.
  final String illustration;

  /// Accent behind the illustration and on the step badge.
  final Color tint;
}

/// A qualification in the Education section.
class EducationItem {
  const EducationItem({
    required this.degree,
    required this.institution,
    required this.period,
    required this.description,
  });

  final String degree;
  final String institution;
  final String period;
  final String description;
}

/// One step on the learning timeline in the Education section.
class Milestone {
  const Milestone({
    required this.when,
    required this.title,
    required this.detail,
    required this.icon,
  });

  final String when;
  final String title;
  final String detail;
  final IconData icon;
}

/// A headline number shown in the stats strip.
class StatItem {
  const StatItem({
    required this.value,
    required this.label,
    required this.icon,
    this.suffix = '',
    this.prefix = '',
  });

  /// Numeric target used by the count-up animation.
  final int value;
  final String label;
  final IconData icon;
  final String suffix;
  final String prefix;
}

/// A contact channel (email, phone, location, social link).
class ContactChannel {
  const ContactChannel({
    required this.label,
    required this.value,
    required this.icon,
    this.url,
  });

  final String label;
  final String value;
  final IconData icon;

  /// Tappable target — `mailto:`, `tel:` or an https URL. Null for
  /// display-only rows such as location.
  final String? url;

  bool get isTappable => url != null && url!.isNotEmpty;
}

/// An anchor in the single-page scroll navigation.
class NavItem {
  const NavItem({required this.label, required this.id});

  final String label;

  /// Stable id used for the URL fragment and section key lookup.
  final String id;
}
