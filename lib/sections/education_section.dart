import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/utils/responsive.dart';
import '../data/models.dart';
import '../data/portfolio_data.dart';
import '../widgets/animated/reveal_on_scroll.dart';
import '../widgets/animated/viewport_trigger.dart';
import '../widgets/glass_card.dart';
import '../widgets/section_shell.dart';
import 'how_i_work_section.dart' show FloatingIllustration;

/// Education: an illustrated degree card, the learning journey as an
/// animated timeline of real milestones, and what was learned on the job.
class EducationSection extends StatelessWidget {
  const EducationSection({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool compact = Responsive.isCompact(context);
    final EducationItem degree = PortfolioData.education.first;

    final Widget illustration = RevealOnScroll(
      scaleFrom: 0.9,
      offsetY: 20,
      child: GlassCard(
        interactive: false,
        padding: EdgeInsets.zero,
        borderRadius: 26,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(25),
          child: ColoredBox(
            color: AppColors.brand.withValues(alpha: 0.05),
            child: const AspectRatio(
              aspectRatio: 4 / 3,
              child: Padding(
                padding: EdgeInsets.all(12),
                child: FloatingIllustration(
                  asset: 'assets/illustrations/education.svg',
                  semanticLabel: 'Graduate with a diploma',
                ),
              ),
            ),
          ),
        ),
      ),
    );

    final Widget degreeCard = RevealOnScroll(
      offsetX: compact ? 0 : 40,
      offsetY: compact ? 28 : 0,
      child: _DegreeCard(degree: degree),
    );

    return SectionShell(
      id: 'education',
      background: theme.colorScheme.surfaceContainerHighest
          .withValues(alpha: theme.brightness == Brightness.dark ? 0.35 : 0.5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const SectionHeader(
            eyebrow: 'Education',
            title: 'Learning that never stopped',
            accent: 'never stopped',
            subtitle: 'A computer applications degree, studied alongside '
                'full-time Flutter work, and everything shipping apps has '
                'taught me since.',
          ),
          const SizedBox(height: 40),
          if (compact)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                illustration,
                const SizedBox(height: 20),
                degreeCard,
              ],
            )
          else
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Expanded(flex: 5, child: illustration),
                  const SizedBox(width: 22),
                  Expanded(flex: 7, child: degreeCard),
                ],
              ),
            ),
          const SizedBox(height: 22),
          const RevealOnScroll(child: _Journey()),
          const SizedBox(height: 22),
          const RevealOnScroll(child: _OnTheJob()),
        ],
      ),
    );
  }
}

class _DegreeCard extends StatelessWidget {
  const _DegreeCard({required this.degree});

  final EducationItem degree;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return GlassCard(
      interactive: false,
      borderRadius: 26,
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: AppColors.primaryGradient,
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: AppColors.brand.withValues(alpha: 0.3),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.school_rounded,
                  color: Colors.white,
                  size: 26,
                ),
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.brand.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: AppColors.brand.withValues(alpha: 0.25),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 13,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      degree.period,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            degree.degree,
            style: theme.textTheme.headlineSmall?.copyWith(fontSize: 22),
          ),
          const SizedBox(height: 4),
          Text(
            degree.institution,
            style: TextStyle(
              fontFamily: 'InstrumentSerif',
              fontStyle: FontStyle.italic,
              fontSize: 21,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 14),
          Text(degree.description, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 18),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final String subject in PortfolioData.degreeSubjects)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: theme.colorScheme.outline),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        Icons.menu_book_outlined,
                        size: 13,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          subject,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w500,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Real milestones on a line that draws itself in when it scrolls into view.
class _Journey extends StatefulWidget {
  const _Journey();

  @override
  State<_Journey> createState() => _JourneyState();
}

class _JourneyState extends State<_Journey>
    with SingleTickerProviderStateMixin, ViewportTriggerMixin<_Journey> {
  late final AnimationController _draw = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  @override
  void onEnterViewport() => _draw.forward();

  @override
  void dispose() {
    _draw.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool vertical = Responsive.isMobile(context);
    final List<Milestone> steps = PortfolioData.learningJourney;

    return GlassCard(
      interactive: false,
      borderRadius: 26,
      padding: EdgeInsets.fromLTRB(26, 24, 26, vertical ? 16 : 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'MY LEARNING JOURNEY',
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.primary,
              letterSpacing: 1.4,
            ),
          ),
          const SizedBox(height: 22),
          AnimatedBuilder(
            animation: _draw,
            builder: (BuildContext context, _) {
              final double t = Curves.easeInOutCubic.transform(_draw.value);
              return vertical
                  ? _vertical(context, steps, t)
                  : _horizontal(context, steps, t);
            },
          ),
        ],
      ),
    );
  }

  /// How far along the line step [i] sits, 0..1.
  double _at(int i, int n) => n == 1 ? 0 : i / (n - 1);

  /// A step lights up once the drawn line has reached it.
  double _lit(double t, int i, int n) =>
      ((t - _at(i, n)) * 6 + 1).clamp(0.0, 1.0);

  Widget _horizontal(BuildContext context, List<Milestone> steps, double t) {
    final int n = steps.length;
    return Column(
      children: <Widget>[
        SizedBox(
          height: 44,
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints c) {
              final double inset = c.maxWidth / n / 2;
              final double span = c.maxWidth - inset * 2;
              return Stack(
                alignment: Alignment.centerLeft,
                children: <Widget>[
                  Positioned(
                    left: inset,
                    width: span,
                    child: Container(
                      height: 3,
                      color: AppColors.brand.withValues(alpha: 0.12),
                    ),
                  ),
                  Positioned(
                    left: inset,
                    width: span * t,
                    child: Container(
                      height: 3,
                      decoration: const BoxDecoration(
                        gradient: AppColors.primaryGradient,
                      ),
                    ),
                  ),
                  for (int i = 0; i < n; i++)
                    Positioned(
                      left: inset + span * _at(i, n) - 22,
                      child: _Dot(step: steps[i], lit: _lit(t, i, n)),
                    ),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            for (int i = 0; i < n; i++)
              Expanded(
                child: Opacity(
                  opacity: 0.35 + 0.65 * _lit(t, i, n),
                  child: _StepText(step: steps[i], center: true),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _vertical(BuildContext context, List<Milestone> steps, double t) {
    final int n = steps.length;
    return Column(
      children: <Widget>[
        for (int i = 0; i < n; i++)
          SizedBox(
            // Fixed rows: the connector's height is a fraction of the row,
            // which needs a bounded height to measure against.
            height: i < n - 1 ? 116 : 92,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                SizedBox(
                  width: 44,
                  child: Column(
                    children: <Widget>[
                      _Dot(step: steps[i], lit: _lit(t, i, n)),
                      if (i < n - 1)
                        Expanded(
                          child: Align(
                            alignment: Alignment.topCenter,
                            child: FractionallySizedBox(
                              heightFactor:
                                  ((t - _at(i, n)) * (n - 1)).clamp(0.0, 1.0),
                              child: Container(
                                width: 3,
                                decoration: const BoxDecoration(
                                  gradient: AppColors.primaryGradient,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 2, bottom: 8),
                    child: Opacity(
                      opacity: 0.35 + 0.65 * _lit(t, i, n),
                      child: _StepText(step: steps[i], singleLine: true),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.step, required this.lit});

  final Milestone step;

  /// 0 = not reached yet, 1 = fully lit.
  final double lit;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Transform.scale(
      scale: 0.8 + 0.2 * lit,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: lit > 0.5 ? AppColors.primaryGradient : null,
          color: lit > 0.5 ? null : theme.colorScheme.surface,
          border: Border.all(
            color: AppColors.brand.withValues(alpha: 0.25 + 0.5 * lit),
            width: 2,
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: AppColors.brand.withValues(alpha: 0.3 * lit),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Icon(
          step.icon,
          size: 20,
          color: lit > 0.5 ? Colors.white : theme.colorScheme.primary,
        ),
      ),
    );
  }
}

class _StepText extends StatelessWidget {
  const _StepText({
    required this.step,
    this.center = false,
    this.singleLine = false,
  });

  final Milestone step;
  final bool center;

  /// Clamp each line, for the fixed-height rows of the phone timeline.
  final bool singleLine;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextAlign align = center ? TextAlign.center : TextAlign.start;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: center ? 6 : 0),
      child: Column(
        crossAxisAlignment:
            center ? CrossAxisAlignment.center : CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            step.when,
            textAlign: align,
            maxLines: singleLine ? 1 : null,
            overflow: singleLine ? TextOverflow.ellipsis : null,
            style: TextStyle(
              fontFamily: 'InstrumentSerif',
              fontStyle: FontStyle.italic,
              fontSize: 19,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            step.title,
            textAlign: align,
            maxLines: singleLine ? 1 : null,
            overflow: singleLine ? TextOverflow.ellipsis : null,
            style: theme.textTheme.titleMedium?.copyWith(fontSize: 15.5),
          ),
          const SizedBox(height: 2),
          Text(
            step.detail,
            textAlign: align,
            maxLines: singleLine ? 1 : null,
            overflow: singleLine ? TextOverflow.ellipsis : null,
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _OnTheJob extends StatelessWidget {
  const _OnTheJob();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool mobile = Responsive.isMobile(context);

    final Widget title = Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(
          Icons.auto_awesome_outlined,
          size: 18,
          color: theme.colorScheme.primary,
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            'Always learning, on the job',
            style: theme.textTheme.titleMedium,
          ),
        ),
      ],
    );

    final Widget tags = Wrap(
      spacing: 8,
      runSpacing: 8,
      children: <Widget>[
        for (final String tag in PortfolioData.learnedOnTheJob)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: AppColors.brand.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: AppColors.brand.withValues(alpha: 0.22),
              ),
            ),
            child: Text(
              tag,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.primary,
              ),
            ),
          ),
      ],
    );

    return GlassCard(
      interactive: false,
      borderRadius: 26,
      padding: const EdgeInsets.all(24),
      child: mobile
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[title, const SizedBox(height: 14), tags],
            )
          : Row(
              children: <Widget>[
                title,
                const SizedBox(width: 24),
                Expanded(child: tags),
              ],
            ),
    );
  }
}
