import 'package:material_ui/material_ui.dart';

import '../foundation/gy_motion.dart';
import '../foundation/gy_radii.dart';
import '../foundation/gy_shape.dart';
import '../foundation/gy_theme.dart';

/// Compact tag for filters and choices.
class GyChip extends StatelessWidget {
  const GyChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onSelected,
    this.onDeleted,
    this.leading,
    this.enabled = true,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool>? onSelected;
  final VoidCallback? onDeleted;
  final Widget? leading;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = GyTheme.of(context);
    final colors = theme.colors;

    final Color fill;
    final Color foreground;
    final Color border;
    if (!enabled) {
      fill = colors.surface;
      foreground = colors.chipDisabledText;
      border = colors.hairline;
    } else if (selected) {
      fill = colors.accentTint;
      foreground = colors.accentLight;
      border = colors.accent;
    } else {
      fill = colors.raised;
      foreground = colors.text;
      border = colors.hairlineStrong;
    }

    final shape = gySquircleBorder(
      radius: GyRadii.chip,
      side: BorderSide(color: border),
    );

    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (selected && enabled && leading == null) ...[
          Icon(Icons.check, size: 15, color: colors.accentLight),
          const SizedBox(width: 8),
        ] else if (leading != null) ...[
          IconTheme(
            data: IconThemeData(
              size: 15,
              color: selected ? colors.accentLight : colors.textSecondary,
            ),
            child: leading!,
          ),
          const SizedBox(width: 8),
        ],
        Text(
          label,
          style: theme.typography.body.copyWith(
            fontSize: 14,
            color: foreground,
            fontWeight: FontWeight.w500,
          ),
        ),
        if (onDeleted != null) ...[
          const SizedBox(width: 8),
          GestureDetector(
            onTap: enabled ? onDeleted : null,
            child: Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                color: selected
                    ? colors.accent.withValues(alpha: 0.25)
                    : const Color.fromRGBO(255, 255, 255, 0.08),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(Icons.close, size: 11, color: foreground),
            ),
          ),
        ],
      ],
    );

    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      label: label,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          customBorder: gySquircleBorder(radius: GyRadii.chip),
          onTap: !enabled || onSelected == null
              ? null
              : () => onSelected!(!selected),
          mouseCursor: enabled && (onSelected != null || onDeleted != null)
              ? SystemMouseCursors.click
              : SystemMouseCursors.basic,
          child: AnimatedContainer(
            duration: GyMotion.fast,
            height: 36,
            padding: EdgeInsets.only(
              left: leading != null && leading is! Icon ? 8 : 14,
              right: onDeleted != null ? 9 : 14,
            ),
            decoration: ShapeDecoration(color: fill, shape: shape),
            child: row,
          ),
        ),
      ),
    );
  }
}
