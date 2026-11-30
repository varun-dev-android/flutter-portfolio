import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Compact pill used for technology tags, badges and metadata.
class TagChip extends StatelessWidget {
  const TagChip({
    super.key,
    required this.label,
    this.icon,
    this.logo,
    this.color,
    this.dense = false,
    this.filled = false,
  });

  final String label;
  final IconData? icon;

  /// SVG brand logo, drawn in place of [icon] when set.
  final String? logo;

  /// Accent colour; falls back to the theme primary.
  final Color? color;

  final bool dense;

  /// When true the chip uses a tinted fill instead of a hairline outline.
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color accent = color ?? theme.colorScheme.primary;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: dense ? 10 : 13,
        vertical: dense ? 5 : 7,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: filled
            ? accent.withValues(alpha: 0.14)
            : theme.colorScheme.surface.withValues(alpha: 0.35),
        border: Border.all(
          color: filled
              ? accent.withValues(alpha: 0.34)
              : theme.colorScheme.outline,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (logo != null) ...<Widget>[
            SvgPicture.asset(
              logo!,
              width: dense ? 12 : 14,
              height: dense ? 12 : 14,
              colorFilter: ColorFilter.mode(accent, BlendMode.srcIn),
            ),
            SizedBox(width: dense ? 5 : 7),
          ] else if (icon != null) ...<Widget>[
            Icon(icon, size: dense ? 12 : 14, color: accent),
            SizedBox(width: dense ? 5 : 7),
          ],
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: dense ? 11.5 : 12.5,
                fontWeight: FontWeight.w500,
                color: filled ? accent : theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
