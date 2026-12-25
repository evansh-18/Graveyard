import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../foundation/gy_radii.dart';
import '../foundation/gy_shape.dart';
import '../foundation/gy_springs.dart';
import '../foundation/gy_theme.dart';

/// Dark squircle shimmer placeholder that cross-fades into [child] when
/// [isLoading] becomes false.
class GySkeleton extends StatefulWidget {
  const GySkeleton({
    super.key,
    this.isLoading = true,
    this.child,
    this.width,
    this.height = 16,
    this.radius,
    this.spring = GySprings.gentle,
  });

  /// When true, the shimmer placeholder is shown.
  final bool isLoading;

  /// Content revealed when loading completes.
  final Widget? child;

  /// Placeholder width. Defaults to expanding.
  final double? width;

  /// Placeholder height.
  final double height;

  /// Squircle radius.
  final double? radius;

  /// Spring used for the content cross-fade.
  final SpringDescription spring;

  @override
  State<GySkeleton> createState() => _GySkeletonState();
}

class _GySkeletonState extends State<GySkeleton> with TickerProviderStateMixin {
  late final AnimationController _shimmer;
  late final GySpringDriver _reveal;

  @override
  void initState() {
    super.initState();
    _shimmer = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _reveal = GySpringDriver(
      vsync: this,
      spring: widget.spring,
      initialValue: widget.isLoading ? 0 : 1,
    )..controller.addListener(_tick);
  }

  void _tick() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncMotion();
  }

  @override
  void didUpdateWidget(GySkeleton oldWidget) {
    super.didUpdateWidget(oldWidget);
    _reveal.spring = widget.spring;
    if (oldWidget.isLoading != widget.isLoading) {
      _reveal.animateTo(
        widget.isLoading ? 0 : 1,
        reduceMotion: gyReduceMotionOf(context),
      );
    }
    _syncMotion();
  }

  void _syncMotion() {
    final reduce = gyReduceMotionOf(context);
    if (reduce || !widget.isLoading) {
      _shimmer.stop();
      _shimmer.value = 0.35;
    } else if (!_shimmer.isAnimating) {
      _shimmer.repeat();
    }
  }

  @override
  void dispose() {
    _reveal.controller.removeListener(_tick);
    _reveal.dispose();
    _shimmer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = GyTheme.of(context).colors;
    final radius = widget.radius ?? GyRadii.sm;
    final reveal = _reveal.value.clamp(0.0, 1.0);
    final reduce = gyReduceMotionOf(context);

    final placeholder = SizedBox(
      width: widget.width,
      height: widget.height,
      child: gyClipSquircle(
        radius: radius,
        child: AnimatedBuilder(
          animation: _shimmer,
          builder: (context, _) {
            final t = reduce ? 0.35 : _shimmer.value;
            return DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment(-1.2 + 2.4 * t, 0),
                  end: Alignment(-0.2 + 2.4 * t, 0),
                  colors: [
                    colors.raised,
                    colors.neutral,
                    colors.raised,
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );

    if (widget.child == null) {
      return placeholder;
    }

    return Stack(
      alignment: Alignment.centerLeft,
      children: [
        Opacity(
          opacity: reveal,
          child: widget.child,
        ),
        if (reveal < 0.999)
          Opacity(
            opacity: 1 - reveal,
            child: placeholder,
          ),
      ],
    );
  }
}

/// Three spectral dots that bounce on a spring-timed loop.
class GyDotsLoader extends StatefulWidget {
  const GyDotsLoader({
    super.key,
    this.size = 8,
    this.color,
    this.spring = GySprings.bouncy,
  });

  /// Diameter of each dot.
  final double size;

  /// Dot color. Defaults to the spectral accent.
  final Color? color;

  /// Spring used to shape the bounce curve.
  final SpringDescription spring;

  @override
  State<GyDotsLoader> createState() => _GyDotsLoaderState();
}

class _GyDotsLoaderState extends State<GyDotsLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(GyDotsLoader oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    if (gyReduceMotionOf(context)) {
      _controller.stop();
      _controller.value = 0.35;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? GyTheme.of(context).colors.accent;
    final curve = GySpringCurve(spring: widget.spring);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < 3; i++) ...[
              if (i > 0) SizedBox(width: widget.size * 0.7),
              _Dot(
                size: widget.size,
                color: color,
                t: curve.transform((_controller.value + i * 0.18) % 1.0),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({
    required this.size,
    required this.color,
    required this.t,
  });

  final double size;
  final Color color;
  final double t;

  @override
  Widget build(BuildContext context) {
    final lift = math.sin(t * math.pi);
    return Transform.translate(
      offset: Offset(0, -lift * size * 0.7),
      child: Transform.scale(
        scale: 0.82 + 0.18 * lift,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}

/// Soft spectral pulse used as a compact activity indicator.
class GyPulseLoader extends StatefulWidget {
  const GyPulseLoader({
    super.key,
    this.size = 28,
    this.color,
    this.spring = GySprings.gentle,
  });

  /// Outer diameter.
  final double size;

  /// Pulse color. Defaults to the spectral accent.
  final Color? color;

  /// Spring used to shape the pulse curve.
  final SpringDescription spring;

  @override
  State<GyPulseLoader> createState() => _GyPulseLoaderState();
}

class _GyPulseLoaderState extends State<GyPulseLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  void _sync() {
    if (gyReduceMotionOf(context)) {
      _controller.stop();
      _controller.value = 0.4;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? GyTheme.of(context).colors.accent;
    final curve = GySpringCurve(spring: widget.spring);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = curve.transform(_controller.value);
        return SizedBox(
          width: widget.size,
          height: widget.size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Transform.scale(
                scale: 0.55 + 0.45 * t,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color.withValues(alpha: 0.18 * (1 - t * 0.4)),
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
              Container(
                width: widget.size * 0.38,
                height: widget.size * 0.38,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Rotating spectral ring loader.
class GyRingLoader extends StatefulWidget {
  const GyRingLoader({
    super.key,
    this.size = 22,
    this.strokeWidth = 2.4,
    this.color,
    this.spring = GySprings.snappy,
  });

  /// Diameter of the ring.
  final double size;

  /// Stroke width.
  final double strokeWidth;

  /// Ring color. Defaults to the spectral accent.
  final Color? color;

  /// Spring used to shape the sweep curve.
  final SpringDescription spring;

  @override
  State<GyRingLoader> createState() => _GyRingLoaderState();
}

class _GyRingLoaderState extends State<GyRingLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  void _sync() {
    if (gyReduceMotionOf(context)) {
      _controller.stop();
      _controller.value = 0.2;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? GyTheme.of(context).colors.accent;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return CustomPaint(
          size: Size.square(widget.size),
          painter: _RingPainter(
            progress: _controller.value,
            color: color,
            strokeWidth: widget.strokeWidth,
            spring: widget.spring,
          ),
        );
      },
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.progress,
    required this.color,
    required this.strokeWidth,
    required this.spring,
  });

  final double progress;
  final Color color;
  final double strokeWidth;
  final SpringDescription spring;

  @override
  void paint(Canvas canvas, Size size) {
    final curve = GySpringCurve(spring: spring);
    final sweep = 0.7 + 0.5 * curve.transform(progress);
    final rect = Offset.zero & size;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      rect.deflate(strokeWidth / 2),
      progress * math.pi * 2,
      sweep,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
