import 'package:flutter/material.dart';

import '../core/utils/responsive.dart';
import '../core/utils/section_navigator.dart';
import 'animated/reveal_on_scroll.dart';

/// Standard wrapper for every page section.
///
/// Owns three things so individual sections don't have to: the anchor
/// [GlobalKey] used by the nav, the responsive gutters and vertical rhythm,
/// and the max-width content column that keeps line length readable on wide
/// displays.
class SectionShell extends StatelessWidget {
  const SectionShell({
    super.key,
    required this.id,
    required this.child,
    this.background,
    this.topPadding,
    this.bottomPadding,
    this.maxWidth = Responsive.maxContentWidth,
  });

  /// Matches an id in `PortfolioData.navItems`.
  final String id;

  final Widget child;

  /// Optional tinted band drawn behind the section to alternate rhythm.
  final Color? background;

  final double? topPadding;
  final double? bottomPadding;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final double spacing = Responsive.sectionSpacing(context);
    final double gutter = Responsive.gutter(context);

    return Container(
      key: SectionScope.read(context).keyFor(id),
      width: double.infinity,
      color: background,
      padding: EdgeInsets.fromLTRB(
        gutter,
        topPadding ?? spacing,
        gutter,
        bottomPadding ?? spacing,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: child,
        ),
      ),
    );
  }
}

/// Eyebrow + title + optional subtitle block that opens each section.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    this.subtitle,
    this.alignment = CrossAxisAlignment.start,
    this.accent,
  });

  /// Small uppercase label above the title.
  final String eyebrow;

  final String title;
  final String? subtitle;
  final CrossAxisAlignment alignment;

  /// A phrase inside [title] set in an italic serif and the brand colour,
  /// for an editorial accent ("Hire the developer who has *already shipped*").
  final String? accent;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool centered = alignment == CrossAxisAlignment.center;
    final double titleSize = Responsive.value<double>(
      context,
      mobile: 30,
      tablet: 36,
      desktop: 42,
    );

    return RevealOnScroll(
      child: Column(
        crossAxisAlignment: alignment,
        children: <Widget>[
          Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 26,
                height: 2,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  eyebrow.toUpperCase(),
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.primary,
                    letterSpacing: 1.6,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _AccentTitle(
            title: title,
            accent: accent,
            textAlign: centered ? TextAlign.center : TextAlign.start,
            style: theme.textTheme.displaySmall!.copyWith(fontSize: titleSize),
          ),
          if (subtitle != null) ...<Widget>[
            const SizedBox(height: 14),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Text(
                subtitle!,
                textAlign: centered ? TextAlign.center : TextAlign.start,
                style: theme.textTheme.bodyLarge,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// A title with an optional phrase set in Instrument Serif italic.
class _AccentTitle extends StatelessWidget {
  const _AccentTitle({
    required this.title,
    required this.accent,
    required this.textAlign,
    required this.style,
  });

  final String title;
  final String? accent;
  final TextAlign textAlign;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final int at = accent == null ? -1 : title.indexOf(accent!);
    if (at < 0) return Text(title, textAlign: textAlign, style: style);

    final TextStyle serif = style.copyWith(
      fontFamily: 'InstrumentSerif',
      fontStyle: FontStyle.italic,
      fontWeight: FontWeight.w400,
      fontSize: (style.fontSize ?? 36) * 1.14,
      letterSpacing: 0,
      color: Theme.of(context).colorScheme.primary,
    );

    return Text.rich(
      TextSpan(
        style: style,
        children: <InlineSpan>[
          TextSpan(text: title.substring(0, at)),
          TextSpan(text: accent, style: serif),
          TextSpan(text: title.substring(at + accent!.length)),
        ],
      ),
      textAlign: textAlign,
    );
  }
}

/// Wraps items in a responsive grid whose column count comes from the current
/// breakpoint. Uses [Wrap] rather than [GridView] so cards size to their own
/// content instead of a fixed aspect ratio.
class ResponsiveWrapGrid extends StatelessWidget {
  const ResponsiveWrapGrid({
    super.key,
    required this.children,
    required this.columns,
    this.spacing = 20,
    this.runSpacing = 20,
  });

  final List<Widget> children;
  final int columns;
  final double spacing;
  final double runSpacing;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        // Upper bound is a safety rail, not a design decision — it must stay
        // above any column count the sections actually ask for.
        final int cols = columns.clamp(1, 6);
        final double itemWidth =
            (constraints.maxWidth - spacing * (cols - 1)) / cols;

        return Wrap(
          spacing: spacing,
          runSpacing: runSpacing,
          children: children
              .map((Widget child) => SizedBox(width: itemWidth, child: child))
              .toList(growable: false),
        );
      },
    );
  }
}
