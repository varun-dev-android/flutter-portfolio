import 'package:flutter/material.dart';

/// Compact pill used for technology tags, badges and metadata.
class TagChip extends StatelessWidget {
  const TagChip({
    super.key,
    required this.label,
    this.icon,
    this.color,
    this.dense = false,
    this.filled = false,
  });

  final String label;
  final IconData? icon;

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
          if (icon != null) ...<Widget>[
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
