import 'package:material_ui/material_ui.dart';

import '../foundation/gy_theme.dart';

/// Horizontal or vertical hairline, optionally with a label.
enum GyDividerLabelAlign { start, center }

/// Hairline separator used between Relics surfaces and inline items.
class GyDivider extends StatelessWidget {
  const GyDivider({
    super.key,
    this.axis = Axis.horizontal,
    this.label,
    this.icon,
    this.labelAlign = GyDividerLabelAlign.center,
    this.thickness = 1,
    this.indent = 0,
    this.endIndent = 0,
    this.color,
    this.labelColor,
  });

  /// Vertical hairline between inline items.
  const GyDivider.vertical({
    super.key,
    this.thickness = 1,
    this.indent = 0,
    this.endIndent = 0,
    this.color,
  })  : axis = Axis.vertical,
        label = null,
        icon = null,
        labelAlign = GyDividerLabelAlign.center,
        labelColor = null;

  final Axis axis;
  final String? label;
  final Widget? icon;
  final GyDividerLabelAlign labelAlign;
  final double thickness;
  final double indent;
  final double endIndent;
  final Color? color;
  final Color? labelColor;

  @override
  Widget build(BuildContext context) {
    final theme = GyTheme.of(context);
    final lineColor = color ?? theme.colors.hairlineStrong;

    if (axis == Axis.vertical) {
      return Padding(
        padding: EdgeInsets.only(top: indent, bottom: endIndent),
        child: SizedBox(
          width: thickness,
          child: ColoredBox(color: lineColor),
        ),
      );
    }

    final line = Expanded(
      child: Container(
        height: thickness,
        margin: EdgeInsets.only(left: indent, right: endIndent),
        color: lineColor,
      ),
    );

    if (label == null && icon == null) {
      return Padding(
        padding: EdgeInsets.only(left: indent, right: endIndent),
        child: SizedBox(
          height: thickness,
          width: double.infinity,
          child: ColoredBox(color: lineColor),
        ),
      );
    }

    final caption = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          IconTheme(
            data: IconThemeData(
              size: 14,
              color: labelColor ?? theme.colors.accentLight,
            ),
            child: icon!,
          ),
          const SizedBox(width: 7),
        ],
        if (label != null)
          Text(
            label!,
            style: theme.typography.overline.copyWith(
              color: labelColor ?? theme.colors.textSecondary,
            ),
          ),
      ],
    );

    if (labelAlign == GyDividerLabelAlign.start) {
      return Row(
        children: [
          caption,
          const SizedBox(width: 14),
          Expanded(
            child: Container(height: thickness, color: lineColor),
          ),
        ],
      );
    }

    return Row(
      children: [
        line,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: caption,
        ),
        Expanded(
          child: Container(
            height: thickness,
            margin: EdgeInsets.only(right: endIndent),
            color: lineColor,
          ),
        ),
      ],
    );
  }
}
