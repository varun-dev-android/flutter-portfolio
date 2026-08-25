import 'dart:ui';

import 'package:flutter/material.dart';

import 'animated/hover_builder.dart';

/// Frosted-glass surface used for every card on the site.
///
/// The glass effect is intentionally restrained — a low-sigma blur plus a
/// translucent fill and a 1px hairline border — so the page reads as premium
/// rather than gimmicky. When [interactive] is true the card lifts, brightens
/// its border and casts a soft accent glow on hover.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(24),
    this.borderRadius = 20,
    this.accent,
    this.onTap,
    this.interactive = true,
    this.blurSigma = 12,
    this.margin,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;

  /// Optional colour used for the hover glow and border tint.
  final Color? accent;

  final VoidCallback? onTap;
  final bool interactive;
  final double blurSigma;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final Color accentColor = accent ?? theme.colorScheme.primary;
    final BorderRadius radius = BorderRadius.circular(borderRadius);

    return HoverBuilder(
      enabled: interactive,
      onTap: onTap,
      builder: (BuildContext context, bool hovered) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOut,
          margin: margin,
          transform: Matrix4.translationValues(0, hovered ? -6 : 0, 0),
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: <BoxShadow>[
              // Base depth — barely visible, keeps cards off the background.
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.34 : 0.06),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
              // Accent glow, hover only.
              if (hovered)
                BoxShadow(
                  color: accentColor.withValues(alpha: isDark ? 0.26 : 0.18),
                  blurRadius: 34,
                  spreadRadius: -6,
                  offset: const Offset(0, 14),
                ),
            ],
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 260),
                padding: padding,
                decoration: BoxDecoration(
                  borderRadius: radius,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: isDark
                        ? <Color>[
                            Colors.white.withValues(alpha: hovered ? 0.09 : 0.06),
                            Colors.white.withValues(alpha: 0.02),
                          ]
                        : <Color>[
                            Colors.white.withValues(alpha: hovered ? 0.95 : 0.80),
                            Colors.white.withValues(alpha: 0.62),
                          ],
                  ),
                  border: Border.all(
                    color: hovered
                        ? accentColor.withValues(alpha: isDark ? 0.55 : 0.42)
                        : theme.colorScheme.outline
                            .withValues(alpha: isDark ? 0.7 : 1),
                    width: 1,
                  ),
                ),
                child: child,
              ),
            ),
          ),
        );
      },
    );
  }
}
