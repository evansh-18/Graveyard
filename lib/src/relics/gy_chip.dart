import 'package:material_ui/material_ui.dart';

import '../foundation/gy_motion.dart';
import '../foundation/gy_radii.dart';
import '../foundation/gy_shape.dart';
import '../foundation/gy_theme.dart';

/// Compact tag for filters and choices.
class GyChip extends StatefulWidget {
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
  State<GyChip> createState() => _GyChipState();
}

class _GyChipState extends State<GyChip> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = GyTheme.of(context);
    final colors = theme.colors;
    final enabled = widget.enabled;
    final selected = widget.selected;
    final hovered =
        _hovered &&
        enabled &&
        (widget.onSelected != null || widget.onDeleted != null);

    final Color fill;
    final Color foreground;
    final Color border;
    if (!enabled) {
      fill = colors.surface;
      foreground = colors.chipDisabledText;
      border = colors.hairline;
    } else if (selected) {
      fill = hovered ? colors.accentSoft : colors.accentTint;
      foreground = colors.accentLight;
      border = colors.accent;
    } else {
      fill = hovered ? colors.neutral : colors.raised;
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
        if (selected && enabled && widget.leading == null) ...[
          Icon(Icons.check, size: 15, color: colors.accentLight),
          const SizedBox(width: 8),
        ] else if (widget.leading != null) ...[
          IconTheme(
            data: IconThemeData(
              size: 15,
              color: selected ? colors.accentLight : colors.textSecondary,
            ),
            child: widget.leading!,
          ),
          const SizedBox(width: 8),
        ],
        Text(
          widget.label,
          style: theme.typography.body.copyWith(
            fontSize: 14,
            color: foreground,
            fontWeight: FontWeight.w500,
          ),
        ),
        if (widget.onDeleted != null) ...[
          const SizedBox(width: 8),
          GestureDetector(
            onTap: enabled ? widget.onDeleted : null,
            child: Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                color: selected
                    ? colors.accent.withValues(alpha: 0.25)
                    : colors.hairline,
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
      label: widget.label,
      child: MouseRegion(
        onEnter: enabled ? (_) => setState(() => _hovered = true) : null,
        onExit: enabled ? (_) => setState(() => _hovered = false) : null,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            customBorder: gySquircleBorder(radius: GyRadii.chip),
            onTap: !enabled || widget.onSelected == null
                ? null
                : () => widget.onSelected!(!selected),
            mouseCursor:
                enabled &&
                    (widget.onSelected != null || widget.onDeleted != null)
                ? SystemMouseCursors.click
                : SystemMouseCursors.basic,
            child: AnimatedContainer(
              duration: GyMotion.fast,
              height: 36,
              padding: EdgeInsets.only(
                left: widget.leading != null && widget.leading is! Icon
                    ? 8
                    : 14,
                right: widget.onDeleted != null ? 9 : 14,
              ),
              decoration: ShapeDecoration(color: fill, shape: shape),
              child: row,
            ),
          ),
        ),
      ),
    );
  }
}
