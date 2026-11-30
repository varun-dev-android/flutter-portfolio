import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/services/resume_service.dart';
import '../core/utils/responsive.dart';
import '../core/utils/section_navigator.dart';
import '../navigation/top_nav_bar.dart';
import '../widgets/animated/hover_builder.dart';
import '../widgets/animated/reveal_on_scroll.dart';
import '../widgets/animated/scroll_linked.dart';

/// A full-width coral band just before the contact form: one bold line, an
/// italic serif accent, and the two actions a recruiter wants at that point.
class CtaBandSection extends StatelessWidget {
  const CtaBandSection({super.key});

  @override
  Widget build(BuildContext context) {
    final double gutter = Responsive.gutter(context);
    final bool mobile = Responsive.isMobile(context);
    final double titleSize = Responsive.value<double>(
      context,
      mobile: 34,
      tablet: 46,
      desktop: 56,
    );

    final TextStyle title = TextStyle(
      fontFamily: 'Sora',
      fontWeight: FontWeight.w700,
      fontSize: titleSize,
      height: 1.1,
      letterSpacing: -1,
      color: Colors.white,
    );

    // The gradient's direction swings as the band crosses the screen, so the
    // colour seems to flow while the reader scrolls past.
    return ScrollLinked(
      builder: (BuildContext context, double t, Widget? child) {
        final double swing = t.clamp(-1.0, 1.0);
        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment(-1 + swing * 0.8, -1),
              end: Alignment(1 - swing * 0.8, 1),
              colors: const <Color>[
                AppColors.brand,
                Color(0xFFF4573D),
                AppColors.brandAccent,
              ],
            ),
          ),
          child: child,
        );
      },
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(
          horizontal: gutter,
          vertical: mobile ? 64 : 96,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 880),
            child: RevealOnScroll(
              scaleFrom: 0.95,
              child: Column(
                children: <Widget>[
                  Text.rich(
                    TextSpan(
                      style: title,
                      children: <InlineSpan>[
                        const TextSpan(text: "Let's build your "),
                        TextSpan(
                          text: 'next app',
                          style: title.copyWith(
                            fontFamily: 'InstrumentSerif',
                            fontStyle: FontStyle.italic,
                            fontWeight: FontWeight.w400,
                            fontSize: titleSize * 1.16,
                            letterSpacing: 0,
                            color: const Color(0xFFFFF1E6),
                          ),
                        ),
                        const TextSpan(text: ' together'),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Open to Flutter Developer roles and freelance projects. '
                    'I reply fast and I am happy to jump on a call.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: mobile ? 15.5 : 17.5,
                      height: 1.6,
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                  ),
                  const SizedBox(height: 32),
                  Wrap(
                    spacing: 14,
                    runSpacing: 14,
                    alignment: WrapAlignment.center,
                    children: <Widget>[
                      _BandButton(
                        label: 'Hire me',
                        icon: Icons.handshake_outlined,
                        filled: true,
                        onTap: () => SectionScope.read(
                          context,
                        ).scrollTo('contact', navBarHeight: kNavBarHeight),
                      ),
                      _BandButton(
                        label: 'Download CV',
                        icon: Icons.file_download_outlined,
                        onTap: ResumeService.download,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// White pill (filled) or white outline button for use on the coral band.
class _BandButton extends StatelessWidget {
  const _BandButton({
    required this.label,
    required this.icon,
    required this.onTap,
    this.filled = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final Color ink = filled ? AppColors.brand : Colors.white;

    return HoverBuilder(
      onTap: onTap,
      builder: (BuildContext context, bool hovered) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          transform: Matrix4.translationValues(0, hovered ? -3 : 0, 0),
          padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 15),
          decoration: BoxDecoration(
            color: filled
                ? Colors.white
                : Colors.white.withValues(alpha: hovered ? 0.16 : 0.08),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: Colors.white.withValues(alpha: filled ? 1 : 0.7),
              width: 1.4,
            ),
            boxShadow: filled
                ? <BoxShadow>[
                    BoxShadow(
                      color: const Color(
                        0xFF24161A,
                      ).withValues(alpha: hovered ? 0.28 : 0.18),
                      blurRadius: hovered ? 26 : 18,
                      offset: const Offset(0, 10),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(icon, size: 19, color: ink),
              const SizedBox(width: 9),
              Text(
                label,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: ink,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
