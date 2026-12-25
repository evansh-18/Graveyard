import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../foundation/gy_radii.dart';
import '../foundation/gy_shape.dart';
import '../foundation/gy_springs.dart';
import '../foundation/gy_theme.dart';
import '../relics/gy_button.dart';
import 'gy_loaders.dart';

/// Visual states for [GyAnimatedButton].
enum GyAnimatedButtonState { idle, loading, success, error }

/// Spring-press button that morphs between idle, loading, success, and error
/// without jumping layout. Variants and sizes match [GyButton].
class GyAnimatedButton extends StatefulWidget {
  const GyAnimatedButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = GyButtonVariant.filled,
    this.size = GyButtonSize.md,
    this.state = GyAnimatedButtonState.idle,
    this.leading,
    this.enabled = true,
    this.expand = false,
    this.successLabel,
    this.errorLabel,
    this.spring = GySprings.snappy,
    this.haptic = true,
  });

  /// Idle label.
  final String label;

  /// Called on tap while idle and enabled.
  final VoidCallback? onPressed;

  /// Emphasis level, aligned with [GyButton].
  final GyButtonVariant variant;

  /// Size token, aligned with [GyButton].
  final GyButtonSize size;

  /// Current morph state.
  final GyAnimatedButtonState state;

  /// Optional leading icon shown in the idle state.
  final Widget? leading;

  /// When false, the button ignores presses.
  final bool enabled;

  /// When true, the button stretches to the parent width.
  final bool expand;

  /// Label shown in the success state. Defaults to [label].
  final String? successLabel;

  /// Label shown in the error state. Defaults to [label].
  final String? errorLabel;

  /// Spring used for press, morph, and shake.
  final SpringDescription spring;

  /// Whether to trigger a light haptic on tap.
  final bool haptic;

  @override
  State<GyAnimatedButton> createState() => _GyAnimatedButtonState();
}

class _GyAnimatedButtonState extends State<GyAnimatedButton>
    with TickerProviderStateMixin {
  late final GySpringDriver _press;
  late final GySpringDriver _shake;
  late final GySpringDriver _morph;
  bool _hovered = false;

  bool get _disabled => !widget.enabled || widget.onPressed == null;
  bool get _interactive =>
      !_disabled && widget.state == GyAnimatedButtonState.idle;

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
  void initState() {
    super.initState();
    _press = GySpringDriver(vsync: this, spring: widget.spring, initialValue: 1)
      ..controller.addListener(_tick);
    _shake = GySpringDriver(vsync: this, spring: GySprings.bouncy)
      ..controller.addListener(_tick);
    _morph = GySpringDriver(vsync: this, spring: widget.spring)
      ..controller.addListener(_tick);
  }

  void _tick() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void didUpdateWidget(GyAnimatedButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    _press.spring = widget.spring;
    _morph.spring = widget.spring;
    if (oldWidget.state != widget.state) {
      final reduce = gyReduceMotionOf(context);
      _morph.jumpTo(0);
      _morph.animateTo(1, reduceMotion: reduce);
      if (widget.state == GyAnimatedButtonState.error) {
        _shake.jumpTo(0);
        _shake.animateTo(1, reduceMotion: reduce, velocity: 8);
      } else {
        _shake.jumpTo(0);
      }
    }
  }

  @override
  void dispose() {
    _press.controller.removeListener(_tick);
    _shake.controller.removeListener(_tick);
    _morph.controller.removeListener(_tick);
    _press.dispose();
    _shake.dispose();
    _morph.dispose();
    super.dispose();
  }

  void _handleTap() {
    if (!_interactive) {
      return;
    }
    if (widget.haptic) {
      unawaited(HapticFeedback.lightImpact());
    }
    widget.onPressed!();
  }

  @override
  Widget build(BuildContext context) {
    final theme = GyTheme.of(context);
    final colors = theme.colors;
    final state = widget.state;
    final hovered = _hovered && _interactive;

    late final Color fill;
    late final Color foreground;
    late final BorderSide side;
    List<BoxShadow>? shadows;

    if (_disabled && state == GyAnimatedButtonState.idle) {
      fill = colors.disabledFill;
      foreground = colors.disabledText;
      side = BorderSide(color: colors.hairline);
    } else if (state == GyAnimatedButtonState.success) {
      fill = colors.success.withValues(alpha: 0.16);
      foreground = colors.success;
      side = BorderSide(color: colors.success.withValues(alpha: 0.35));
    } else if (state == GyAnimatedButtonState.error) {
      fill = colors.error.withValues(alpha: 0.16);
      foreground = colors.error;
      side = BorderSide(color: colors.error.withValues(alpha: 0.35));
    } else if (state == GyAnimatedButtonState.loading) {
      fill = colors.loadingFill;
      foreground = colors.onAccent.withValues(alpha: 0.9);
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
    final textStyle = theme.typography
        .button(_fontSize)
        .copyWith(color: foreground);
    final morph = _morph.value.clamp(0.0, 1.0);
    final shakeX = state == GyAnimatedButtonState.error
        ? math.sin(_shake.value * math.pi * 6) *
              (1 - _shake.value.clamp(0.0, 1.0)) *
              8
        : 0.0;

    final label = switch (state) {
      GyAnimatedButtonState.success => widget.successLabel ?? widget.label,
      GyAnimatedButtonState.error => widget.errorLabel ?? widget.label,
      _ => widget.label,
    };

    Widget content;
    switch (state) {
      case GyAnimatedButtonState.loading:
        content = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            GyRingLoader(size: 15, strokeWidth: 2, color: foreground),
            const SizedBox(width: 8),
            Text(label, style: textStyle),
          ],
        );
      case GyAnimatedButtonState.success:
        content = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_rounded, size: 17, color: foreground),
            const SizedBox(width: 8),
            Text(label, style: textStyle),
          ],
        );
      case GyAnimatedButtonState.error:
        content = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.close_rounded, size: 17, color: foreground),
            const SizedBox(width: 8),
            Text(label, style: textStyle),
          ],
        );
      case GyAnimatedButtonState.idle:
        content = Row(
          mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (widget.leading != null) ...[
              IconTheme(
                data: IconThemeData(color: foreground, size: 17),
                child: widget.leading!,
              ),
              const SizedBox(width: 8),
            ],
            Text(label, style: textStyle),
          ],
        );
    }

    Widget button = AnimatedContainer(
      duration: gyReduceMotionOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 180),
      height: _height,
      padding: EdgeInsets.symmetric(horizontal: _paddingX),
      decoration: ShapeDecoration(color: fill, shape: shape, shadows: shadows),
      child: Center(
        child: Opacity(
          opacity: 0.4 + 0.6 * morph,
          child: Transform.scale(scale: 0.96 + 0.04 * morph, child: content),
        ),
      ),
    );

    if (widget.expand) {
      button = SizedBox(width: double.infinity, child: button);
    }

    return Semantics(
      button: true,
      enabled: _interactive,
      label: label,
      child: MouseRegion(
        onEnter: _interactive ? (_) => setState(() => _hovered = true) : null,
        onExit: _interactive ? (_) => setState(() => _hovered = false) : null,
        cursor: _interactive
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        child: GestureDetector(
          onTapDown: _interactive
              ? (_) => _press.animateTo(
                  0.96,
                  reduceMotion: gyReduceMotionOf(context),
                )
              : null,
          onTapUp: _interactive
              ? (_) =>
                    _press.animateTo(1, reduceMotion: gyReduceMotionOf(context))
              : null,
          onTapCancel: _interactive
              ? () =>
                    _press.animateTo(1, reduceMotion: gyReduceMotionOf(context))
              : null,
          onTap: _interactive ? _handleTap : null,
          child: Transform.translate(
            offset: Offset(shakeX, 0),
            child: Transform.scale(scale: _press.value, child: button),
          ),
        ),
      ),
    );
  }
}
