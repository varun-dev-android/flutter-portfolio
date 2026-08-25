import 'package:flutter/material.dart';

import '../../core/utils/section_navigator.dart';

/// Fires a one-shot callback the first time the widget enters the viewport.
///
/// Shared by every scroll-triggered animation on the page so the detection
/// logic exists in one place.
///
/// Detection has two sources, and it needs both:
///
///  * the page scroll controller, for content the reader scrolls down to; and
///  * a short warm-up window of frame callbacks after mount, for content that
///    is already on screen at load. A single first-frame check is not enough
///    there — Flutter Web paints before the bundled web fonts finish loading,
///    and the reflow that follows moves everything on the page. A widget
///    measured during that first frame can report a position it no longer
///    has a moment later, and with no scroll to re-trigger it, it would stay
///    stuck in its pre-animation state forever.
mixin ViewportTriggerMixin<T extends StatefulWidget> on State<T> {
  ScrollController? _scrollController;
  bool _triggered = false;
  int _warmUpFrames = 0;

  /// ~1.5s at 60fps — comfortably longer than font loading and initial layout.
  static const int _maxWarmUpFrames = 90;

  /// Fraction of the viewport height the widget's top edge must cross before
  /// it counts as visible. Override to trigger earlier or later.
  @protected
  double get triggerFraction => 0.88;

  /// Called once, the first time the widget becomes visible.
  @protected
  void onEnterViewport();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final ScrollController controller =
        SectionScope.read(context).scrollController;
    if (identical(controller, _scrollController)) return;

    _scrollController?.removeListener(_check);
    _scrollController = controller..addListener(_check);
    _scheduleWarmUpCheck();
  }

  /// Re-checks once per frame until the widget triggers or the warm-up window
  /// closes, so a post-font-load reflow cannot be missed.
  void _scheduleWarmUpCheck() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_triggered || !mounted) return;

      _check();

      if (!_triggered && _warmUpFrames++ < _maxWarmUpFrames) {
        _scheduleWarmUpCheck();
        // Post-frame callbacks only run when a frame is produced; request one
        // explicitly rather than relying on some other animation to drive it.
        WidgetsBinding.instance.scheduleFrame();
      }
    });
  }

  void _check() {
    if (_triggered || !mounted) return;

    final RenderObject? box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;

    final double top = box.localToGlobal(Offset.zero).dy;
    final double viewportHeight = MediaQuery.sizeOf(context).height;

    if (top < viewportHeight * triggerFraction) {
      _triggered = true;
      _detach();
      onEnterViewport();
    }
  }

  void _detach() => _scrollController?.removeListener(_check);

  @override
  void dispose() {
    _detach();
    super.dispose();
  }
}
