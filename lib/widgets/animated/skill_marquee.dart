import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../core/utils/section_navigator.dart';
import '../../data/models.dart';
import '../../data/portfolio_data.dart';
import '../tag_chip.dart';

/// An endless ribbon of technology chips drifting sideways.
///
/// Built on an infinite [ListView] that a [Ticker] nudges forward each
/// frame, so only the chips on screen exist at any moment. User scrolling is
/// disabled and the ribbon's scroll notifications are swallowed, so it never
/// interferes with the page's own scrolling or scrollbar.
class SkillMarquee extends StatefulWidget {
  const SkillMarquee({
    super.key,
    this.speed = 38,
    this.reverse = false,
    this.offset = 0,
  });

  /// Logical pixels per second.
  final double speed;

  /// Drifts the other way, for a second row moving against the first.
  final bool reverse;

  /// Starts this many skills into the list, so stacked rows do not repeat
  /// the same chips one above the other.
  final int offset;

  @override
  State<SkillMarquee> createState() => _SkillMarqueeState();
}

class _SkillMarqueeState extends State<SkillMarquee>
    with SingleTickerProviderStateMixin {
  final ScrollController _controller = ScrollController();
  final List<Skill> _skills = PortfolioData.allSkills;
  late final Ticker _ticker;
  Duration _last = Duration.zero;

  /// The page's scroll controller, when there is one: scrolling the page
  /// kicks the ribbon forward, like a belt the reader is pulling.
  ScrollController? _page;
  double _lastPage = 0;
  double _boost = 0;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((Duration elapsed) {
      final double dt = (elapsed - _last).inMicroseconds / 1e6;
      _last = elapsed;
      if (dt <= 0 || dt > 0.25) return;

      final ScrollController? page = _page;
      if (page != null && page.hasClients) {
        final double pixels = page.position.pixels;
        final double velocity = (pixels - _lastPage).abs() / dt;
        _lastPage = pixels;
        final double target = (velocity * 0.45).clamp(0.0, 520.0);
        // Rise quickly with the scroll, then ease back to cruising speed.
        _boost = target > _boost
            ? _boost + (target - _boost) * math.min(1, dt * 10)
            : _boost * math.exp(-dt * 2.6);
      }

      if (_controller.hasClients) {
        _controller.jumpTo(_controller.offset + (widget.speed + _boost) * dt);
      }
    })..start();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _page = context
        .getInheritedWidgetOfExactType<SectionScope>()
        ?.notifier
        ?.scrollController;
  }

  @override
  void dispose() {
    _ticker.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Color fade = Theme.of(context).scaffoldBackgroundColor;

    return SizedBox(
      height: 46,
      child: ShaderMask(
        // Fade both ends so chips glide in and out rather than being cut.
        shaderCallback: (Rect bounds) => LinearGradient(
          colors: <Color>[
            fade.withValues(alpha: 0),
            fade,
            fade,
            fade.withValues(alpha: 0),
          ],
          stops: const <double>[0, 0.08, 0.92, 1],
        ).createShader(bounds),
        blendMode: BlendMode.dstIn,
        child: NotificationListener<ScrollNotification>(
          onNotification: (_) => true,
          child: ListView.builder(
            controller: _controller,
            scrollDirection: Axis.horizontal,
            reverse: widget.reverse,
            physics: const NeverScrollableScrollPhysics(),
            itemBuilder: (BuildContext context, int i) {
              final Skill skill = _skills[(i + widget.offset) % _skills.length];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                child: TagChip(
                  label: skill.name,
                  icon: skill.icon,
                  logo: skill.logo,
                  color: skill.color,
                  filled: true,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
