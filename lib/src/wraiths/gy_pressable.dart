import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../foundation/gy_springs.dart';
import '../foundation/gy_theme.dart';

/// Spring-scaled tap and hover wrapper for any child.
class GyPressable extends StatefulWidget {
  const GyPressable({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.pressedScale = 0.96,
    this.hoverScale = 1.02,
    this.enabled = true,
    this.haptic = true,
    this.glow = true,
    this.spring = GySprings.snappy,
    this.borderRadius,
  });

  /// Content that scales on hover and press.
  final Widget child;

  /// Called on tap when [enabled] is true.
  final VoidCallback? onTap;

  /// Called on long press when [enabled] is true.
  final VoidCallback? onLongPress;

  /// Scale applied while the pointer is down.
  final double pressedScale;

  /// Scale applied while the pointer hovers.
  final double hoverScale;

  /// When false, gestures and hover scaling are ignored.
  final bool enabled;

  /// Whether to trigger a light haptic on tap.
  final bool haptic;

  /// Whether to paint a spectral glow that intensifies on hover.
  final bool glow;

  /// Spring used for scale and glow transitions.
  final SpringDescription spring;

  /// Optional clip radius for the glow. Defaults to a soft rectangle.
  final double? borderRadius;

  @override
  State<GyPressable> createState() => _GyPressableState();
}

class _GyPressableState extends State<GyPressable>
    with SingleTickerProviderStateMixin {
  late final GySpringDriver _driver;
  bool _hovered = false;
  bool _pressed = false;
  bool _reduceMotion = false;

  bool get _interactive => widget.enabled && (widget.onTap != null || widget.onLongPress != null);

  @override
  void initState() {
    super.initState();
    _driver = GySpringDriver(
      vsync: this,
      spring: widget.spring,
      initialValue: 1,
    )..controller.addListener(_tick);
  }

  void _tick() {
    if (mounted) {
      setState(() {});
    }
  }

  double get _targetScale {
    if (!_interactive) {
      return 1;
    }
    if (_pressed) {
      return widget.pressedScale;
    }
    if (_hovered) {
      return widget.hoverScale;
    }
    return 1;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = gyReduceMotionOf(context);
  }

  void _animate() {
    if (!mounted) {
      return;
    }
    _driver.spring = widget.spring;
    _driver.animateTo(
      _targetScale,
      reduceMotion: _reduceMotion,
    );
  }

  @override
  void didUpdateWidget(GyPressable oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled) {
      _hovered = false;
      _pressed = false;
    }
    _animate();
  }

  @override
  void dispose() {
    _driver.controller.removeListener(_tick);
    _driver.dispose();
    super.dispose();
  }

  void _handleTap() {
    if (!_interactive || widget.onTap == null) {
      return;
    }
    if (widget.haptic) {
      unawaited(HapticFeedback.lightImpact());
    }
    widget.onTap!();
  }

  @override
  Widget build(BuildContext context) {
    final colors = GyTheme.of(context).colors;
    final scale = _driver.value;
    final glowStrength = ((_hovered ? 0.22 : 0.0) + (_pressed ? 0.08 : 0.0))
        .clamp(0.0, 0.4);

    Widget child = widget.child;
    if (widget.glow) {
      child = DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(widget.borderRadius ?? 16),
          boxShadow: glowStrength == 0
              ? null
              : [
                  BoxShadow(
                    color: colors.accent.withValues(alpha: glowStrength),
                    blurRadius: 22,
                    spreadRadius: -6,
                  ),
                ],
        ),
        child: child,
      );
    }

    return Semantics(
      button: widget.onTap != null,
      enabled: _interactive,
      child: MouseRegion(
        cursor: _interactive
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        onEnter: (_) {
          if (!_interactive) {
            return;
          }
          _hovered = true;
          _animate();
        },
        onExit: (_) {
          _hovered = false;
          _pressed = false;
          _animate();
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: _interactive
              ? (_) {
                  _pressed = true;
                  _animate();
                }
              : null,
          onTapUp: _interactive
              ? (_) {
                  _pressed = false;
                  _animate();
                }
              : null,
          onTapCancel: _interactive
              ? () {
                  _pressed = false;
                  _animate();
                }
              : null,
          onTap: _interactive ? _handleTap : null,
          onLongPress: _interactive ? widget.onLongPress : null,
          child: Transform.scale(
            scale: scale,
            child: child,
          ),
        ),
      ),
    );
  }
}
