import 'package:flutter/material.dart';

/// A column that shows its first [visibleCount] children and hides the rest
/// behind a "show more" toggle, expanding with an animated resize.
///
/// Used on phones, where long paragraphs and bullet lists become a wall of
/// text. When every child already fits in [visibleCount], no toggle renders.
class ShowMoreColumn extends StatefulWidget {
  const ShowMoreColumn({
    super.key,
    required this.children,
    required this.visibleCount,
    this.moreLabel = 'Read more',
    this.lessLabel = 'Show less',
    this.crossAxisAlignment = CrossAxisAlignment.start,
  });

  final List<Widget> children;
  final int visibleCount;
  final String moreLabel;
  final String lessLabel;
  final CrossAxisAlignment crossAxisAlignment;

  @override
  State<ShowMoreColumn> createState() => _ShowMoreColumnState();
}

class _ShowMoreColumnState extends State<ShowMoreColumn> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool collapsible = widget.children.length > widget.visibleCount;
    final List<Widget> shown = !collapsible || _expanded
        ? widget.children
        : widget.children.take(widget.visibleCount).toList();

    return Column(
      crossAxisAlignment: widget.crossAxisAlignment,
      children: <Widget>[
        AnimatedSize(
          duration: const Duration(milliseconds: 380),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: Column(
            crossAxisAlignment: widget.crossAxisAlignment,
            children: shown,
          ),
        ),
        if (collapsible)
          TextButton.icon(
            style: TextButton.styleFrom(
              foregroundColor: theme.colorScheme.primary,
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
              textStyle: theme.textTheme.labelLarge,
            ),
            onPressed: () => setState(() => _expanded = !_expanded),
            icon: AnimatedRotation(
              turns: _expanded ? 0.5 : 0,
              duration: const Duration(milliseconds: 300),
              child: const Icon(Icons.keyboard_arrow_down_rounded, size: 20),
            ),
            label: Text(
              _expanded
                  ? widget.lessLabel
                  : '${widget.moreLabel} '
                      '(${widget.children.length - widget.visibleCount})',
            ),
          ),
      ],
    );
  }
}
