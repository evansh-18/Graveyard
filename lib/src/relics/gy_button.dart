import 'package:material_ui/material_ui.dart';

import '../foundation/gy_motion.dart';
import '../foundation/gy_radii.dart';
import '../foundation/gy_shape.dart';
import '../foundation/gy_theme.dart';

/// Emphasis levels for [GyButton].
enum GyButtonVariant { filled, tonal, outlined, text }

/// Size tokens for [GyButton]. Heights are 34 / 42 / 52.
enum GyButtonSize { sm, md, lg }

/// Relics button with four emphasis levels, three sizes, and loading/disabled
/// states. Optional [leading] and [trailing] icons sit beside the label.
class GyButton extends StatefulWidget {
  const GyButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = GyButtonVariant.filled,
    this.size = GyButtonSize.md,
    this.leading,
    this.trailing,
    this.loading = false,
    this.enabled = true,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final GyButtonVariant variant;
  final GyButtonSize size;
  final Widget? leading;
  final Widget? trailing;
  final bool loading;
  final bool enabled;
  final bool expand;

  @override
  State<GyButton> createState() => _GyButtonState();
}

class _GyButtonState extends State<GyButton> {
  bool _hovered = false;

  bool get _disabled => !widget.enabled || widget.onPressed == null;
  bool get _interactive => !_disabled && !widget.loading;

  double get _height {
    switch (widget.size) {
      case GyButtonSize.sm:
        return 34;
      case GyButtonSize.md:
        return 42;
      case GyButtonSize.lg:
        return 52;
    }
  }

  double get _paddingX {
    switch (widget.size) {
      case GyButtonSize.sm:
        return 14;
      case GyButtonSize.md:
        return 18;
      case GyButtonSize.lg:
        return 24;
    }
  }

  double get _fontSize {
    switch (widget.size) {
      case GyButtonSize.sm:
        return 13;
      case GyButtonSize.md:
        return 14.5;
      case GyButtonSize.lg:
        return 16;
    }
  }

  double get _radius {
    switch (widget.size) {
      case GyButtonSize.sm:
        return GyRadii.buttonSm;
      case GyButtonSize.md:
        return GyRadii.buttonMd;
      case GyButtonSize.lg:
        return GyRadii.buttonLg;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = GyTheme.of(context).colors;
    final type = GyTheme.of(context).typography;
    final hovered = _hovered && _interactive;

    late final Color fill;
    late final Color foreground;
    late final BorderSide side;
    List<BoxShadow>? shadows;

    if (_disabled && !widget.loading) {
      fill = colors.disabledFill;
      foreground = colors.disabledText;
      side = BorderSide(color: colors.hairline);
    } else if (widget.loading) {
      fill = colors.loadingFill;
      foreground = colors.onAccent.withValues(alpha: 0.8);
      side = BorderSide.none;
    } else {
      switch (widget.variant) {
        case GyButtonVariant.filled:
          fill = hovered ? colors.accentHover : colors.accent;
          foreground = colors.onAccent;
          side = BorderSide.none;
          shadows = [
            BoxShadow(
              color: (hovered ? colors.accentHover : colors.accent).withValues(
                alpha: 0.7,
              ),
              offset: const Offset(0, 8),
              blurRadius: 22,
              spreadRadius: -10,
            ),
          ];
        case GyButtonVariant.tonal:
          fill = hovered ? colors.accentSoft : colors.accentTint;
          foreground = colors.accentLight;
          side = BorderSide(color: colors.accent.withValues(alpha: 0.22));
        case GyButtonVariant.outlined:
          fill = hovered ? colors.raised : const Color(0x00000000);
          foreground = colors.text;
          side = BorderSide(color: colors.hairlineStrong);
        case GyButtonVariant.text:
          fill = hovered ? colors.accentTint : const Color(0x00000000);
          foreground = hovered ? colors.accentHover : colors.accentLight;
          side = BorderSide.none;
      }
    }

    final shape = gySquircleBorder(radius: _radius, side: side);
    final textStyle = type.button(_fontSize).copyWith(color: foreground);

    final children = <Widget>[
      if (widget.loading)
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: SizedBox(
            width: 15,
            height: 15,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: colors.onAccent,
              backgroundColor: colors.onAccent.withValues(alpha: 0.25),
            ),
          ),
        )
      else if (widget.leading != null)
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: IconTheme(
            data: IconThemeData(color: foreground, size: 17),
            child: widget.leading!,
          ),
        ),
      Text(widget.label, style: textStyle),
      if (!widget.loading && widget.trailing != null)
        Padding(
          padding: const EdgeInsets.only(left: 8),
          child: IconTheme(
            data: IconThemeData(color: foreground, size: 17),
            child: widget.trailing!,
          ),
        ),
    ];

    Widget button = AnimatedContainer(
      duration: GyMotion.fast,
      curve: GyMotion.standard,
      height: _height,
      padding: EdgeInsets.symmetric(horizontal: _paddingX),
      decoration: ShapeDecoration(color: fill, shape: shape, shadows: shadows),
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (widget.variant == GyButtonVariant.filled &&
              !_disabled &&
              !widget.loading)
            Positioned(
              top: 0,
              left: 8,
              right: 8,
              child: Container(
                height: 1,
                color: const Color.fromRGBO(255, 255, 255, 0.25),
              ),
            ),
          Row(
            mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: children,
          ),
        ],
      ),
    );

    if (widget.expand) {
      button = SizedBox(width: double.infinity, child: button);
    }

    return Semantics(
      button: true,
      enabled: _interactive,
      label: widget.label,
      child: MouseRegion(
        onEnter: _interactive ? (_) => setState(() => _hovered = true) : null,
        onExit: _interactive ? (_) => setState(() => _hovered = false) : null,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            customBorder: gySquircleBorder(radius: _radius),
            onTap: _interactive ? widget.onPressed : null,
            mouseCursor: _interactive
                ? SystemMouseCursors.click
                : SystemMouseCursors.basic,
            child: button,
          ),
        ),
      ),
    );
  }
}
