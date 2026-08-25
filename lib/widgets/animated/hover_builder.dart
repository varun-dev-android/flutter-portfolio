import 'package:flutter/material.dart';

/// Rebuilds [builder] whenever the pointer enters or leaves the child.
///
/// Used everywhere a card, chip or link needs a hover treatment, so the
/// mouse-region plumbing is written once instead of in every widget.
class HoverBuilder extends StatefulWidget {
  const HoverBuilder({
    super.key,
    required this.builder,
    this.onTap,
    this.cursor = SystemMouseCursors.click,
    this.enabled = true,
  });

  final Widget Function(BuildContext context, bool isHovered) builder;
  final VoidCallback? onTap;
  final MouseCursor cursor;

  /// When false the hover state is pinned to `false` and taps are ignored.
  final bool enabled;

  @override
  State<HoverBuilder> createState() => _HoverBuilderState();
}

class _HoverBuilderState extends State<HoverBuilder> {
  bool _hovered = false;

  void _setHovered(bool value) {
    if (!widget.enabled || _hovered == value) return;
    setState(() => _hovered = value);
  }

  @override
  Widget build(BuildContext context) {
    final Widget child = widget.builder(context, _hovered && widget.enabled);

    return MouseRegion(
      cursor: widget.enabled && widget.onTap != null
          ? widget.cursor
          : MouseCursor.defer,
      onEnter: (_) => _setHovered(true),
      onExit: (_) => _setHovered(false),
      child: widget.onTap == null
          ? child
          : GestureDetector(
              onTap: widget.enabled ? widget.onTap : null,
              behavior: HitTestBehavior.opaque,
              child: child,
            ),
    );
  }
}
