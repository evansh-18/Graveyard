import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../foundation/gy_radii.dart';
import '../foundation/gy_springs.dart';
import '../foundation/gy_theme.dart';
import 'gy_portal_assets.dart';
import 'gy_portal_capture.dart';
import 'gy_portal_fallback.dart';
import 'gy_portal_kind.dart';
import 'gy_portal_origin.dart';
import 'gy_portal_painter.dart';

/// Shared engine for every Graveyard portal transition.
///
/// Snapshots the outgoing and incoming surfaces, then composites them with the
/// matching fragment shader. When shaders or snapshots are unavailable, a
/// canvas fallback is painted instead. Reduced motion cross-fades.
class GyPortalTransition extends StatefulWidget {
  const GyPortalTransition({
    super.key,
    required this.kind,
    required this.animation,
    required this.child,
    this.outgoing,
    this.origin,
    this.color,
    this.radius,
    this.curve,
    this.direction = const Offset(-1, 0),
    this.captureRouteBackground = false,
  });

  /// Transition family.
  final GyPortalKind kind;

  /// Drive from 0 (outgoing) to 1 (incoming).
  final Animation<double> animation;

  /// Incoming page or view.
  final Widget child;

  /// Optional outgoing view. Switchers pass the previous child.
  final Widget? outgoing;

  /// Tap, alignment, offset, or rect anchor.
  final Object? origin;

  /// Accent used by ember, ink, and glass edges. Defaults to theme accent.
  final Color? color;

  /// Squircle radius for hero and metaball morphs.
  final double? radius;

  /// Optional curve applied to [animation]. Defaults to the kind's spring.
  final Curve? curve;

  /// Sweep / curl direction.
  final Offset direction;

  /// When true, snapshots the route underneath as the outgoing frame.
  final bool captureRouteBackground;

  @override
  State<GyPortalTransition> createState() => _GyPortalTransitionState();
}

class _GyPortalTransitionState extends State<GyPortalTransition> {
  final GlobalKey _incomingKey = GlobalKey();
  final GlobalKey _outgoingKey = GlobalKey();
  ui.FragmentShader? _shader;
  ui.Image? _from;
  ui.Image? _to;
  ui.Image? _placeholder;
  bool _assetsRequested = false;
  bool _reduceMotion = false;
  bool _captured = false;

  @override
  void initState() {
    super.initState();
    widget.animation.addListener(_tick);
    widget.animation.addStatusListener(_onStatus);
    _ensureAssets();
  }

  @override
  void didUpdateWidget(GyPortalTransition oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animation != widget.animation) {
      oldWidget.animation.removeListener(_tick);
      oldWidget.animation.removeStatusListener(_onStatus);
      widget.animation.addListener(_tick);
      widget.animation.addStatusListener(_onStatus);
    }
    if (oldWidget.kind != widget.kind) {
      _shader?.dispose();
      _shader = null;
      _ensureAssets();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = gyReduceMotionOf(context);
  }

  @override
  void dispose() {
    widget.animation.removeListener(_tick);
    widget.animation.removeStatusListener(_onStatus);
    _shader?.dispose();
    _from?.dispose();
    _to?.dispose();
    _placeholder?.dispose();
    super.dispose();
  }

  void _tick() {
    if (mounted) {
      setState(() {});
    }
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.forward ||
        status == AnimationStatus.reverse) {
      _captureSoon();
    }
  }

  void _ensureAssets() {
    if (GyPortalAssets.program(widget.kind) != null) {
      _shader ??= GyPortalAssets.program(widget.kind)!.fragmentShader();
      return;
    }
    if (_assetsRequested) {
      return;
    }
    _assetsRequested = true;
    GyPortalAssets.load().then((_) {
      if (!mounted) {
        return;
      }
      setState(() {
        final program = GyPortalAssets.program(widget.kind);
        if (program != null) {
          _shader = program.fragmentShader();
        }
      });
    });
  }

  void _captureSoon() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _capture();
      }
    });
  }

  void _capture() {
    if (_captured && _from != null && _to != null) {
      return;
    }
    // Capture at 1x to avoid readback stalls on web and during route pushes.
    final incoming = gySnapshotKey(_incomingKey);
    ui.Image? outgoing;
    if (widget.outgoing != null) {
      outgoing = gySnapshotKey(_outgoingKey);
    } else if (widget.captureRouteBackground) {
      outgoing = gySnapshotRouteBackground(context);
    }
    if (incoming == null && outgoing == null) {
      return;
    }
    setState(() {
      if (outgoing != null) {
        _from?.dispose();
        _from = outgoing;
      }
      if (incoming != null) {
        _to?.dispose();
        _to = incoming;
      }
      _captured = _from != null && _to != null;
    });
  }

  double get _progress {
    final raw = widget.animation.value;
    final curve = widget.curve;
    if (curve == null) {
      return raw;
    }
    return curve.transform(raw.clamp(0.0, 1.0));
  }

  bool get _inFlight {
    final status = widget.animation.status;
    return status == AnimationStatus.forward ||
        status == AnimationStatus.reverse ||
        (widget.animation.value > 0 && widget.animation.value < 1);
  }

  @override
  Widget build(BuildContext context) {
    final theme = GyTheme.of(context);
    final color = widget.color ?? theme.colors.accent;
    final radius = widget.radius ?? GyRadii.card;
    final origin =
        GyPortalOrigin.maybeFrom(widget.origin) ??
        const GyPortalOrigin.alignment(Alignment.center);
    final progress = _reduceMotion
        ? widget.animation.value.clamp(0.0, 1.0)
        : _progress;

    if (_reduceMotion) {
      return _crossFade(progress);
    }

    if (!_inFlight && widget.animation.value >= 1) {
      return widget.child;
    }
    if (!_inFlight && widget.animation.value <= 0) {
      return widget.outgoing ?? widget.child;
    }

    if (!_captured) {
      _captureSoon();
    }

    final incoming = RepaintBoundary(
      key: _incomingKey,
      child: widget.child,
    );
    final outgoing = widget.outgoing == null
        ? null
        : RepaintBoundary(
            key: _outgoingKey,
            child: widget.outgoing,
          );

    final snapshotsReady = _from != null && _to != null;
    final useShader = snapshotsReady && _shader != null;
    final liveRouteFallback = widget.outgoing == null && !snapshotsReady;

    return ClipRect(
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (outgoing != null)
            Opacity(opacity: snapshotsReady ? 0 : 1, child: outgoing),
          Opacity(
            opacity: snapshotsReady ? 0 : progress.clamp(0.0, 1.0),
            child: incoming,
          ),
          if (snapshotsReady)
            Positioned.fill(
              child: CustomPaint(
                painter: useShader
                    ? GyPortalShaderPainter(
                        shader: _shader!,
                        kind: widget.kind,
                        progress: progress,
                        origin: origin,
                        color: color,
                        radius: radius,
                        direction: widget.direction,
                        from: _from!,
                        to: _to!,
                      )
                    : GyPortalFallbackPainter(
                        kind: widget.kind,
                        progress: progress,
                        origin: origin,
                        color: color,
                        canvasColor: theme.colors.canvas,
                        radius: radius,
                        from: _from,
                        to: _to,
                      ),
              ),
            )
          else if (!liveRouteFallback && _to != null)
            Positioned.fill(
              child: CustomPaint(
                painter: GyPortalFallbackPainter(
                  kind: widget.kind,
                  progress: progress,
                  origin: origin,
                  color: color,
                  canvasColor: theme.colors.canvas,
                  radius: radius,
                  from: _from ?? _placeholderImage(theme.colors.canvas),
                  to: _to,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _crossFade(double progress) {
    return Stack(
      fit: StackFit.expand,
      children: [
        if (widget.outgoing != null)
          Opacity(
            opacity: 1 - progress,
            child: widget.outgoing,
          ),
          Opacity(
            opacity: progress,
            child: widget.child,
          ),
      ],
    );
  }

  ui.Image _placeholderImage(Color color) {
    return _placeholder ??= gySolidPortalImage(color);
  }
}
