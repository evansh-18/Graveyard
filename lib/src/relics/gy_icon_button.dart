import 'package:material_ui/material_ui.dart';

import '../foundation/gy_motion.dart';
import '../foundation/gy_radii.dart';
import '../foundation/gy_shape.dart';
import '../foundation/gy_theme.dart';

/// Squircle or circular silhouette for [GyIconButton].
enum GyIconButtonShape { squircle, circle }

/// Emphasis levels for [GyIconButton].
enum GyIconButtonVariant { filled, tonal, outlined, ghost }

/// Size tokens for [GyIconButton]. Boxes are 34 / 44 / 54.
enum GyIconButtonSize { sm, md, lg }

/// Icon-only action in a squircle or circle.
class GyIconButton extends StatefulWidget {
  const GyIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.shape = GyIconButtonShape.squircle,
    this.variant = GyIconButtonVariant.tonal,
    this.size = GyIconButtonSize.md,
    this.enabled = true,
    this.selected = false,
    this.color,
    this.tooltip,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final GyIconButtonShape shape;
  final GyIconButtonVariant variant;
  final GyIconButtonSize size;
  final bool enabled;
  final bool selected;
  final Color? color;
  final String? tooltip;

  @override
  State<GyIconButton> createState() => _GyIconButtonState();
}

class _GyIconButtonState extends State<GyIconButton> {
  bool _hovered = false;

  bool get _disabled => !widget.enabled || widget.onPressed == null;

  double get _box {
    switch (widget.size) {
      case GyIconButtonSize.sm:
        return 34;
      case GyIconButtonSize.md:
        return 44;
      case GyIconButtonSize.lg:
        return 54;
    }
  }

  double get _iconSize {
    switch (widget.size) {
      case GyIconButtonSize.sm:
        return 16;
      case GyIconButtonSize.md:
        return 19;
      case GyIconButtonSize.lg:
        return 23;
    }
  }

  double get _radius {
    final circular = widget.shape == GyIconButtonShape.circle;
    switch (widget.size) {
      case GyIconButtonSize.sm:
        return circular ? GyRadii.iconButtonCircleSm : GyRadii.iconButtonSm;
      case GyIconButtonSize.md:
        return circular ? GyRadii.iconButtonCircleMd : GyRadii.iconButtonMd;
      case GyIconButtonSize.lg:
        return circular ? GyRadii.iconButtonCircleLg : GyRadii.iconButtonLg;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = GyTheme.of(context).colors;
    final circular = widget.shape == GyIconButtonShape.circle;
    final hovered = _hovered && !_disabled;

    late final Color fill;
    late final Color foreground;
    late final BorderSide side;

    if (_disabled) {
      fill = colors.surface;
      foreground = colors.disabledIcon;
      side = BorderSide(color: colors.hairline);
    } else if (widget.selected) {
      fill = hovered ? colors.accentSoft : colors.accentTint;
      foreground = widget.color ?? colors.accentLight;
      side = BorderSide(color: colors.accentBorder);
    } else {
      switch (widget.variant) {
        case GyIconButtonVariant.filled:
          fill = hovered ? colors.accentHover : colors.accent;
          foreground = widget.color ?? colors.onAccent;
          side = BorderSide.none;
        case GyIconButtonVariant.tonal:
          fill = hovered ? colors.neutral : colors.raised;
          foreground = widget.color ?? colors.text;
          side = BorderSide(color: colors.hairline);
        case GyIconButtonVariant.outlined:
          fill = hovered ? colors.raised : const Color(0x00000000);
          foreground = widget.color ?? colors.text;
          side = BorderSide(color: colors.hairlineStrong);
        case GyIconButtonVariant.ghost:
          fill = hovered ? colors.raised : const Color(0x00000000);
          foreground = widget.color ?? colors.textSecondary;
          side = BorderSide.none;
      }
    }

    final border = gyShapeBorder(
      radius: _radius,
      circular: circular,
      side: side,
    );

    Widget button = AnimatedContainer(
      duration: GyMotion.fast,
      width: _box,
      height: _box,
      decoration: ShapeDecoration(color: fill, shape: border),
      alignment: Alignment.center,
      child: Icon(widget.icon, size: _iconSize, color: foreground),
    );

    button = MouseRegion(
      onEnter: _disabled ? null : (_) => setState(() => _hovered = true),
      onExit: _disabled ? null : (_) => setState(() => _hovered = false),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          customBorder: gyShapeBorder(radius: _radius, circular: circular),
          onTap: _disabled ? null : widget.onPressed,
          mouseCursor: _disabled
              ? SystemMouseCursors.basic
              : SystemMouseCursors.click,
          child: button,
        ),
      ),
    );

    button = Semantics(
      button: true,
      enabled: !_disabled,
      label: widget.tooltip,
      child: button,
    );

    if (widget.tooltip != null) {
      button = Tooltip(message: widget.tooltip!, child: button);
    }

    return button;
  }
}
