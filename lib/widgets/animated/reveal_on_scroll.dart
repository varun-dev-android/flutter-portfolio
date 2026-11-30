import 'dart:async';

import 'package:flutter/material.dart';

import 'viewport_trigger.dart';

/// Fades and slides its child in the first time it scrolls into view.
///
/// Deliberately one-shot: the animation plays once and the trigger detaches,
/// so scrolling back up does not re-run it. That keeps the page calm rather
/// than constantly animating.
class RevealOnScroll extends StatefulWidget {
  const RevealOnScroll({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.offsetY = 28,
    this.offsetX = 0,
    this.scaleFrom = 1,
    this.duration = const Duration(milliseconds: 620),
  });

  final Widget child;

  /// Stagger applied before the animation starts — used to cascade grid items.
  final Duration delay;

  /// Distance in logical pixels the child travels upward as it appears.
  final double offsetY;

  /// Horizontal travel; negative slides in from the left, positive from the
  /// right. Used to alternate cards so a list does not all rise the same way.
  final double offsetX;

  /// Starting scale, grown to 1 — e.g. 0.92 for a gentle "pop" in.
  final double scaleFrom;

  final Duration duration;

  @override
  State<RevealOnScroll> createState() => _RevealOnScrollState();
}

class _RevealOnScrollState extends State<RevealOnScroll>
    with SingleTickerProviderStateMixin, ViewportTriggerMixin<RevealOnScroll> {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );

  late final Animation<double> _fade = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
  );

  /// Travel distance in logical pixels.
  ///
  /// Deliberately not a [SlideTransition]: that translates by a *fraction of
  /// the child's own height*, so a tall card would fly in from hundreds of
  /// pixels away while a short one barely moved. A fixed pixel offset keeps
  /// the motion identical for every element on the page.
  late final Animation<double> _slide = Tween<double>(
    begin: widget.offsetY,
    end: 0,
  ).animate(
    CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
  );

  @override
  void onEnterViewport() {
    if (widget.delay == Duration.zero) {
      _controller.forward();
      return;
    }
    // A Timer rather than Future.delayed so dispose can cancel it: an
    // element scrolled past and unmounted inside its delay would otherwise
    // leave a callback pending.
    _delayTimer = Timer(widget.delay, () {
      if (mounted) _controller.forward();
    });
  }

  Timer? _delayTimer;

  @override
  void dispose() {
    _delayTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: AnimatedBuilder(
        animation: _slide,
        // The child subtree is built once and reused across every frame of
        // the animation — only the transform changes.
        child: widget.child,
        builder: (BuildContext context, Widget? child) {
          final double t = 1 - _slide.value / (widget.offsetY == 0 ? 1 : widget.offsetY);
          final double progress = widget.offsetY == 0 ? _fade.value : t;
          Widget out = Transform.translate(
            offset: Offset(
              widget.offsetX * (1 - progress),
              widget.offsetY == 0 ? 0 : _slide.value,
            ),
            child: child,
          );
          if (widget.scaleFrom != 1) {
            out = Transform.scale(
              scale: widget.scaleFrom + (1 - widget.scaleFrom) * progress,
              child: out,
            );
          }
          return out;
        },
      ),
    );
  }
}
