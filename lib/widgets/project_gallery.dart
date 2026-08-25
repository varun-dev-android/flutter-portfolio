import 'package:flutter/material.dart';

import '../data/models.dart';
import 'animated/hover_builder.dart';
import 'device_mockup.dart';

/// Paged screenshot viewer for a project.
///
/// Screenshots arrive in mixed shapes — portrait store graphics, raw phone
/// captures, and landscape captures of the web-based builder — so every image
/// is laid out with [BoxFit.contain] over a tinted backdrop rather than being
/// cropped to a fixed frame. That keeps a 16:9 desktop screenshot and a 9:20
/// phone screenshot equally readable in the same gallery.
///
/// Paging is manual. Nothing moves until the reader asks it to, which keeps a
/// page of eight galleries from turning into eight competing animations.
class ProjectGallery extends StatefulWidget {
  const ProjectGallery({
    super.key,
    required this.project,
    this.height = 420,
  });

  final Project project;
  final double height;

  @override
  State<ProjectGallery> createState() => _ProjectGalleryState();
}

class _ProjectGalleryState extends State<ProjectGallery> {
  int _index = 0;

  /// Tracks paging direction so the cross-fade slides the right way.
  bool _forward = true;

  List<String> get _shots => widget.project.screenshots;

  void _go(int delta) {
    if (_shots.length < 2) return;
    setState(() {
      _forward = delta > 0;
      _index = (_index + delta) % _shots.length;
      if (_index < 0) _index += _shots.length;
    });
  }

  void _jumpTo(int i) {
    if (i == _index) return;
    setState(() {
      _forward = i > _index;
      _index = i;
    });
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color accent = widget.project.accent;
    final bool isDark = theme.brightness == Brightness.dark;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        HoverBuilder(
          cursor: MouseCursor.defer,
          builder: (BuildContext context, bool hovered) {
            return SizedBox(
              height: widget.height,
              child: Stack(
                children: <Widget>[
                  // Tinted stage the artwork sits on.
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: <Color>[
                            accent.withValues(alpha: isDark ? 0.26 : 0.18),
                            accent.withValues(alpha: isDark ? 0.06 : 0.05),
                          ],
                        ),
                        border: Border.all(
                          color: accent.withValues(alpha: 0.24),
                        ),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: Padding(
                      padding: const EdgeInsets.all(22),
                      child: _content(),
                    ),
                  ),
                  if (_shots.length > 1) ...<Widget>[
                    _arrow(
                      alignment: Alignment.centerLeft,
                      icon: Icons.chevron_left_rounded,
                      visible: hovered,
                      onTap: () => _go(-1),
                    ),
                    _arrow(
                      alignment: Alignment.centerRight,
                      icon: Icons.chevron_right_rounded,
                      visible: hovered,
                      onTap: () => _go(1),
                    ),
                    Positioned(
                      top: 14,
                      right: 14,
                      child: _Counter(
                        current: _index + 1,
                        total: _shots.length,
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        ),
        if (_shots.length > 1) ...<Widget>[
          const SizedBox(height: 16),
          _Dots(
            count: _shots.length,
            active: _index,
            accent: accent,
            onTap: _jumpTo,
          ),
        ],
      ],
    );
  }

  Widget _content() {
    if (_shots.isEmpty) {
      // No real screenshots for this project — fall back to the generated
      // device mockup so the row still reads as complete.
      return Center(
        child: DeviceMockup(project: widget.project, height: widget.height - 44),
      );
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 380),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: (Widget child, Animation<double> animation) {
        final Animation<Offset> slide = Tween<Offset>(
          begin: Offset(_forward ? 0.06 : -0.06, 0),
          end: Offset.zero,
        ).animate(animation);
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(position: slide, child: child),
        );
      },
      child: _GalleryImage(
        key: ValueKey<String>(_shots[_index]),
        asset: _shots[_index],
        fallback: DeviceMockup(
          project: widget.project,
          height: widget.height - 44,
        ),
      ),
    );
  }

  Widget _arrow({
    required Alignment alignment,
    required IconData icon,
    required bool visible,
    required VoidCallback onTap,
  }) {
    return Align(
      alignment: alignment,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 200),
          // Always reachable on touch devices, where there is no hover.
          opacity: visible ? 1 : 0.32,
          child: HoverBuilder(
            onTap: onTap,
            builder: (BuildContext context, bool hovered) {
              final ThemeData theme = Theme.of(context);
              return Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: hovered
                      ? theme.colorScheme.primary
                      : Colors.black.withValues(alpha: 0.45),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.22),
                  ),
                ),
                child: Icon(icon, size: 22, color: Colors.white),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// A single screenshot, contained and rounded, with a placeholder while it
/// decodes.
class _GalleryImage extends StatelessWidget {
  const _GalleryImage({
    super.key,
    required this.asset,
    required this.fallback,
  });

  final String asset;
  final Widget fallback;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Image.asset(
        asset,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
        errorBuilder: (BuildContext c, Object e, StackTrace? st) => fallback,
        frameBuilder: (
          BuildContext context,
          Widget child,
          int? frame,
          bool wasSynchronouslyLoaded,
        ) {
          if (wasSynchronouslyLoaded) return child;
          return AnimatedOpacity(
            opacity: frame == null ? 0 : 1,
            duration: const Duration(milliseconds: 300),
            child: child,
          );
        },
      ),
    );
  }
}

class _Counter extends StatelessWidget {
  const _Counter({required this.current, required this.total});

  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: Colors.black.withValues(alpha: 0.45),
        border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
      ),
      child: Text(
        '$current / $total',
        style: const TextStyle(
          fontFamily: 'Inter',
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({
    required this.count,
    required this.active,
    required this.accent,
    required this.onTap,
  });

  final int count;
  final int active;
  final Color accent;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List<Widget>.generate(count, (int i) {
        final bool isActive = i == active;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: HoverBuilder(
            onTap: () => onTap(i),
            builder: (BuildContext context, bool hovered) {
              return AnimatedContainer(
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeOut,
                // The active dot stretches into a pill so the position in the
                // set is readable at a glance.
                width: isActive ? 22 : 8,
                height: 8,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  color: isActive
                      ? accent
                      : theme.colorScheme.onSurfaceVariant
                          .withValues(alpha: hovered ? 0.6 : 0.28),
                ),
              );
            },
          ),
        );
      }),
    );
  }
}
