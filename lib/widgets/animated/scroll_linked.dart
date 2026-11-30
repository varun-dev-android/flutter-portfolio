import 'package:flutter/material.dart';

import '../../core/utils/section_navigator.dart';

/// Builds a scroll-driven effect from where this widget sits in the viewport.
///
/// [builder] receives `t`: 0 when the widget's centre is at the viewport's
/// centre, negative once it has scrolled above it and positive while it is
/// still below, measured in viewport heights (so -0.5 means half a screen
/// above the centre). Unlike `RevealOnScroll`, which plays once, this tracks
/// the scroll continuously, for parallax and other effects that follow the
/// reader's thumb.
///
/// Only [builder]'s output rebuilds on scroll; [child] is built once. Effects
/// are switched off when the platform asks for reduced motion.
class ScrollLinked extends StatefulWidget {
  const ScrollLinked({super.key, required this.builder, this.child});

  final Widget Function(BuildContext context, double t, Widget? child) builder;
  final Widget? child;

  @override
  State<ScrollLinked> createState() => _ScrollLinkedState();
}

class _ScrollLinkedState extends State<ScrollLinked> {
  final ValueNotifier<double> _t = ValueNotifier<double>(0);
  ScrollController? _controller;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Read without subscribing: the page navigator notifies on every scroll
    // and this widget already listens to the controller directly.
    final SectionScope? scope =
        context.getInheritedWidgetOfExactType<SectionScope>();
    final ScrollController? controller = scope?.notifier?.scrollController;
    if (identical(controller, _controller)) return;

    _controller?.removeListener(_measure);
    _controller = controller?..addListener(_measure);
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
  }

  void _measure() {
    if (!mounted) return;
    final RenderObject? box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize || !box.attached) return;

    final double viewport = MediaQuery.sizeOf(context).height;
    if (viewport <= 0) return;

    final double centre =
        box.localToGlobal(Offset(0, box.size.height / 2)).dy;
    final double t = (centre - viewport / 2) / viewport;

    // Off-screen widgets keep their last value; skip sub-pixel changes.
    if ((t - _t.value).abs() > 0.001) _t.value = t;
  }

  @override
  void dispose() {
    _controller?.removeListener(_measure);
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.of(context).disableAnimations) {
      return widget.builder(context, 0, widget.child);
    }
    return ValueListenableBuilder<double>(
      valueListenable: _t,
      child: widget.child,
      builder: (BuildContext context, double t, Widget? child) =>
          widget.builder(context, t, child),
    );
  }
}
