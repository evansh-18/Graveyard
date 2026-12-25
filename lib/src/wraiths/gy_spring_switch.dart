import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../foundation/gy_shape.dart';
import '../foundation/gy_springs.dart';
import '../foundation/gy_theme.dart';

/// Tactile squircle toggle whose thumb stretches during travel and snaps
/// across on a spring curve.
class GySpringSwitch extends StatefulWidget {
  const GySpringSwitch({
    super.key,
    required this.value,
    this.onChanged,
    this.enabled = true,
    this.spring = GySprings.bouncy,
    this.haptic = true,
  });

  /// Whether the switch is on.
  final bool value;

  /// Called when the user toggles the switch.
  final ValueChanged<bool>? onChanged;

  /// When false, the switch ignores input.
  final bool enabled;

  /// Spring used for thumb travel.
  final SpringDescription spring;

  /// Whether to trigger a light haptic on toggle.
  final bool haptic;

  @override
  State<GySpringSwitch> createState() => _GySpringSwitchState();
}

class _GySpringSwitchState extends State<GySpringSwitch>
    with SingleTickerProviderStateMixin {
  late final GySpringDriver _driver;

  static const double _width = 52;
  static const double _height = 32;
  static const double _thumb = 24;

  bool get _interactive => widget.enabled && widget.onChanged != null;

  @override
  void initState() {
    super.initState();
    _driver = GySpringDriver(
      vsync: this,
      spring: widget.spring,
      initialValue: widget.value ? 1 : 0,
    )..controller.addListener(_tick);
  }

  void _tick() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void didUpdateWidget(GySpringSwitch oldWidget) {
    super.didUpdateWidget(oldWidget);
    _driver.spring = widget.spring;
    if (oldWidget.value != widget.value) {
      _driver.animateTo(
        widget.value ? 1 : 0,
        reduceMotion: gyReduceMotionOf(context),
      );
    }
  }

  @override
  void dispose() {
    _driver.controller.removeListener(_tick);
    _driver.dispose();
    super.dispose();
  }

  void _toggle() {
    if (!_interactive) {
      return;
    }
    if (widget.haptic) {
      unawaited(HapticFeedback.selectionClick());
    }
    widget.onChanged!(!widget.value);
  }

  @override
  Widget build(BuildContext context) {
    final colors = GyTheme.of(context).colors;
    final t = _driver.value.clamp(0.0, 1.0);
    const travel = _width - _thumb - 8;
    final stretch = (1 - (2 * t - 1).abs()) * 8;
    final thumbWidth = _thumb + stretch;
    final left = 4 + t * travel - stretch / 2;

    final trackColor = Color.lerp(
      widget.enabled ? colors.raised : colors.disabledFill,
      colors.accent,
      t,
    )!;

    return Semantics(
      toggled: widget.value,
      enabled: _interactive,
      button: true,
      child: MouseRegion(
        cursor: _interactive
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        child: GestureDetector(
          onTap: _interactive ? _toggle : null,
          child: SizedBox(
            width: _width,
            height: _height,
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: trackColor,
                shape: gySquircleBorder(
                  radius: _height / 2,
                  side: BorderSide(
                    color: t > 0.5
                        ? colors.accentBorder
                        : colors.hairlineStrong,
                  ),
                ),
                shadows: t > 0.05
                    ? [
                        BoxShadow(
                          color: colors.accentLight.withValues(alpha: 0.35 * t),
                          blurRadius: 16,
                          spreadRadius: -4,
                        ),
                      ]
                    : null,
              ),
              child: Stack(
                children: [
                  Positioned(
                    left: left.clamp(2, _width - thumbWidth - 2),
                    top: (_height - _thumb) / 2,
                    child: Container(
                      width: thumbWidth,
                      height: _thumb,
                      decoration: ShapeDecoration(
                        color: widget.enabled
                            ? colors.text
                            : colors.disabledIcon,
                        shape: gySquircleBorder(radius: _thumb / 2),
                      ),
                    ),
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
