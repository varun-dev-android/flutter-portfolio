import 'package:flutter/material.dart';

/// Owns the scroll controller and the per-section [GlobalKey]s that power the
/// single-page anchor navigation.
///
/// Widgets register their section key once during build; the nav bar and hero
/// buttons then scroll to a section by its string id.
class SectionNavigator extends ChangeNotifier {
  SectionNavigator({required this.ids, List<String>? trackedIds})
      : trackedIds = trackedIds ?? ids {
    for (final String id in ids) {
      _keys[id] = GlobalKey(debugLabel: 'section-$id');
    }
    scrollController.addListener(_onScroll);
  }

  /// Ordered ids of every anchored section, top to bottom. Each one gets a
  /// [GlobalKey] so it can be scrolled to.
  final List<String> ids;

  /// Subset of [ids] that the nav bar highlights. Sections without a nav link
  /// (the "Why hire me" band, the footer) are anchored but never become the
  /// active item, so the nav never blanks out over them.
  final List<String> trackedIds;

  final ScrollController scrollController = ScrollController();
  final Map<String, GlobalKey> _keys = <String, GlobalKey>{};

  String _activeId = '';
  double _offset = 0;

  /// Id of the section currently occupying the viewport.
  String get activeId => _activeId.isEmpty ? trackedIds.first : _activeId;

  /// Current scroll offset in pixels — used to condense the nav bar.
  double get offset => _offset;

  /// Fraction of the page scrolled, 0..1, for the reading-progress bar.
  double get progress {
    final ScrollPosition? pos = _position;
    if (pos == null) return 0;
    final double max = pos.maxScrollExtent;
    if (max <= 0) return 0;
    return (pos.pixels / max).clamp(0.0, 1.0);
  }

  /// The attached scroll position, but only once it is safe to read extents
  /// from. On the very first frame a position exists without content
  /// dimensions, and touching [ScrollPosition.maxScrollExtent] then throws.
  ScrollPosition? get _position {
    if (!scrollController.hasClients) return null;
    final ScrollPosition pos = scrollController.position;
    return pos.hasContentDimensions && pos.hasPixels ? pos : null;
  }

  GlobalKey keyFor(String id) => _keys[id]!;

  /// Smoothly scrolls the given section to the top of the viewport, leaving
  /// room for the fixed nav bar.
  Future<void> scrollTo(String id, {double navBarHeight = 74}) async {
    final BuildContext? ctx = _keys[id]?.currentContext;
    final ScrollPosition? pos = _position;
    if (ctx == null || pos == null) return;

    final RenderObject? box = ctx.findRenderObject();
    if (box is! RenderBox) return;

    final double sectionTop = box.localToGlobal(Offset.zero).dy;
    final double target = (pos.pixels + sectionTop - navBarHeight)
        .clamp(0.0, pos.maxScrollExtent);

    _activeId = id;
    notifyListeners();

    await scrollController.animateTo(
      target,
      duration: const Duration(milliseconds: 720),
      curve: Curves.easeInOutCubic,
    );
  }

  void _onScroll() {
    final ScrollPosition? pos = _position;
    if (pos == null) return;

    final double newOffset = pos.pixels;
    final bool crossedThreshold =
        (_offset > 12) != (newOffset > 12); // nav bar condense point
    _offset = newOffset;

    final String detected = _detectActive();
    if (detected != _activeId || crossedThreshold) {
      _activeId = detected;
      notifyListeners();
    } else {
      // Progress bar still needs to repaint on every frame of scroll; it
      // listens through its own selector so a lightweight notify is fine.
      notifyListeners();
    }
  }

  /// The active section is the last one whose top edge is above the
  /// "reading line" a third of the way down the viewport.
  String _detectActive() {
    String active = trackedIds.first;
    for (final String id in trackedIds) {
      final BuildContext? ctx = _keys[id]?.currentContext;
      if (ctx == null) continue;
      final RenderObject? box = ctx.findRenderObject();
      if (box is! RenderBox || !box.hasSize) continue;

      final double top = box.localToGlobal(Offset.zero).dy;
      final double readingLine =
          MediaQuery.sizeOf(ctx).height * 0.34;
      if (top <= readingLine) {
        active = id;
      }
    }

    // Snap to the final section once the page bottoms out, so the last nav
    // item can always become active even if the section is short.
    final ScrollPosition? pos = _position;
    if (pos != null && pos.pixels >= pos.maxScrollExtent - 4) {
      active = trackedIds.last;
    }
    return active;
  }

  @override
  void dispose() {
    scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }
}

/// Inherited access to the page-wide [SectionNavigator].
class SectionScope extends InheritedNotifier<SectionNavigator> {
  const SectionScope({
    super.key,
    required SectionNavigator navigator,
    required super.child,
  }) : super(notifier: navigator);

  static SectionNavigator of(BuildContext context) {
    final SectionScope? scope =
        context.dependOnInheritedWidgetOfExactType<SectionScope>();
    assert(scope != null, 'SectionScope was not found in the widget tree.');
    return scope!.notifier!;
  }

  /// Reads the navigator without subscribing to its notifications — used by
  /// buttons that only ever call [SectionNavigator.scrollTo].
  static SectionNavigator read(BuildContext context) {
    final SectionScope? scope =
        context.getInheritedWidgetOfExactType<SectionScope>();
    assert(scope != null, 'SectionScope was not found in the widget tree.');
    return scope!.notifier!;
  }
}
