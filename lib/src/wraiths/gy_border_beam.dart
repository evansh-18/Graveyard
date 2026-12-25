import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../foundation/gy_springs.dart';
import '../foundation/gy_theme.dart';
import 'border_beam/gy_beam_layers.dart';
import 'border_beam/gy_beam_types.dart';

export 'border_beam/gy_beam_types.dart' show GyBeamTuning;

/// The three glowing-border beam families.
enum GyBorderBeamType {
  /// Beam travels around the full border.
  rotate,

  /// Beam travels along the bottom edge.
  line,

  /// Glow breathes in place.
  pulse,
}

/// Palette used by [GyBorderBeam]. Matches the original BorderBeam palettes.
enum GyBorderBeamColor { colorful, mono, ocean, sunset }

/// Animated border beam around a card, button, or input.
///
/// The travelling beam, shaders, spec, and layer math are the same as the
/// original `border_beam` project. [radius] must match the child's
/// circular corner radius. For [GyBorderBeamType.pulse] with [pulseOutside],
/// the child must be opaque and needs free space around it for the glow.
///
/// When [wrap] is true, [child] is placed on a Graveyard surface whose
/// circular radius matches the beam.
class GyBorderBeam extends StatefulWidget {
  const GyBorderBeam({
    super.key,
    required this.child,
    this.type = GyBorderBeamType.rotate,
    this.colorVariant = GyBorderBeamColor.colorful,
    this.glowIntensity = 1,
    this.duration,
    this.radius,
    this.active = true,
    this.padding,
    this.width,
    this.height,
    this.wrap = true,
    this.compact = false,
    this.pulseOutside = false,
    this.surfaceColor,
    this.hueRange = 30,
    this.staticColors = false,
    this.brightness,
    this.saturation,
    this.tuning = GyBeamTuning.none,
    this.onActivate,
    this.onDeactivate,
  });

  /// Content placed inside the beam.
  final Widget child;

  /// Beam family: rotate, line, or pulse.
  final GyBorderBeamType type;

  /// Palette. Defaults to colorful, matching the original beam.
  final GyBorderBeamColor colorVariant;

  /// Glow strength from 0 to 1. Maps to the original `strength` option.
  final double glowIntensity;

  /// Cycle duration. Defaults to the spec timing for [type].
  final Duration? duration;

  /// Circular corner radius. Must match the child. Defaults to the spec
  /// radius for the selected size (`32` for compact rotate, otherwise `16`).
  final double? radius;

  /// Fades the beam in (0.6 s) or out (0.5 s).
  final bool active;

  /// Inner padding when [wrap] is true.
  final EdgeInsetsGeometry? padding;

  /// Optional width of the wrapped surface.
  final double? width;

  /// Optional height of the wrapped surface.
  final double? height;

  /// When true, wraps [child] in a Graveyard surface with circular corners.
  final bool wrap;

  /// Uses the compact rotate preset (`sm`) instead of `md`.
  final bool compact;

  /// For [GyBorderBeamType.pulse], paints the glow outside the child.
  final bool pulseOutside;

  /// Fill of the wrapped surface. Defaults to the theme surface color.
  final Color? surfaceColor;

  /// Hue oscillation range in degrees for colourful palettes.
  final double hueRange;

  /// Disables hue shifting.
  final bool staticColors;

  /// Optional brightness override.
  final double? brightness;

  /// Optional saturation override.
  final double? saturation;

  /// Per-layer strength dials. Defaults to the original effect.
  final GyBeamTuning tuning;

  /// Called after the fade-in completes.
  final VoidCallback? onActivate;

  /// Called after the fade-out completes.
  final VoidCallback? onDeactivate;

  /// Loads shaders and the beam spec. Safe to call more than once.
  static Future<void> precache() => _GyBeamAssets.load();

  @override
  State<GyBorderBeam> createState() => _GyBorderBeamState();
}

/// Shared shader and spec cache.
class _GyBeamAssets {
  _GyBeamAssets._();

  static Json? spec;
  static ui.FragmentProgram? rotate;
  static ui.FragmentProgram? blob;
  static Future<void>? _loading;

  static const _shaderRotate = 'packages/graveyard/shaders/beam_rotate.frag';
  static const _shaderBlob = 'packages/graveyard/shaders/beam_blob.frag';
  static const _shaderRotateLocal = 'shaders/beam_rotate.frag';
  static const _shaderBlobLocal = 'shaders/beam_blob.frag';
  static const _specAsset = 'packages/graveyard/assets/beam-spec.json';
  static const _specAssetLocal = 'assets/beam-spec.json';

  /// Loads the spec and fragment programs. Failures leave the child unpainted.
  static Future<void> load() => _loading ??= _load();

  static Future<void> _load() async {
    try {
      spec = jsonDecode(await _loadString(_specAsset, _specAssetLocal)) as Json;
    } catch (_) {
      spec = null;
    }
    try {
      rotate = await _loadShader(_shaderRotate, _shaderRotateLocal);
      blob = await _loadShader(_shaderBlob, _shaderBlobLocal);
    } catch (_) {
      rotate = null;
      blob = null;
    }
  }

  static Future<String> _loadString(String packaged, String local) async {
    try {
      return await rootBundle.loadString(packaged);
    } catch (_) {
      return rootBundle.loadString(local);
    }
  }

  static Future<ui.FragmentProgram> _loadShader(
    String packaged,
    String local,
  ) async {
    try {
      return await ui.FragmentProgram.fromAsset(packaged);
    } catch (_) {
      return ui.FragmentProgram.fromAsset(local);
    }
  }
}

/// One clock, so every beam on screen stays in step.
final Stopwatch _clock = Stopwatch()..start();
double get _now => _clock.elapsedMicroseconds / 1e6;

class _GyBorderBeamState extends State<GyBorderBeam>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  final ValueNotifier<int> _frame = ValueNotifier(0);
  ui.FragmentShader? _rotate, _blob;

  double _from = 0, _target = 0, _start = 0, _length = 0;
  bool _settled = true;
  bool _reduceMotion = false;

  double get _fade {
    if (_length <= 0) return _target;
    final p = ((_now - _start) / _length).clamp(0.0, 1.0);
    return _from + (_target - _from) * cubicBezier(0.25, 0.1, 0.25, 1, p);
  }

  GyBeamSize get _size {
    switch (widget.type) {
      case GyBorderBeamType.rotate:
        return widget.compact ? GyBeamSize.sm : GyBeamSize.md;
      case GyBorderBeamType.line:
        return GyBeamSize.line;
      case GyBorderBeamType.pulse:
        return widget.pulseOutside
            ? GyBeamSize.pulseOutside
            : GyBeamSize.pulseInner;
    }
  }

  GyBeamColorVariant get _variant {
    switch (widget.colorVariant) {
      case GyBorderBeamColor.colorful:
        return GyBeamColorVariant.colorful;
      case GyBorderBeamColor.mono:
        return GyBeamColorVariant.mono;
      case GyBorderBeamColor.ocean:
        return GyBeamColorVariant.ocean;
      case GyBorderBeamColor.sunset:
        return GyBeamColorVariant.sunset;
    }
  }

  double get _radius {
    if (widget.radius != null) {
      return widget.radius!;
    }
    return widget.compact && widget.type == GyBorderBeamType.rotate ? 32 : 16;
  }

  @override
  void initState() {
    super.initState();
    if (_GyBeamAssets.spec != null &&
        _GyBeamAssets.rotate != null &&
        _GyBeamAssets.blob != null) {
      _ready();
    } else {
      GyBorderBeam.precache().then((_) {
        if (mounted) setState(_ready);
      });
    }
  }

  void _ready() {
    if (_GyBeamAssets.rotate == null || _GyBeamAssets.blob == null) {
      return;
    }
    _rotate = _GyBeamAssets.rotate!.fragmentShader();
    _blob = _GyBeamAssets.blob!.fragmentShader();
    if (widget.active) _setActive(true);
  }

  void _setActive(bool on) {
    _from = _fade;
    _target = on ? 1 : 0;
    _start = _now;
    _length = on ? 0.6 : 0.5;
    _settled = false;
    _resume();
  }

  void _resume() {
    if (!_ticker.isActive) _ticker.start();
  }

  bool get _still =>
      _reduceMotion && !_size.isPulse; // pulse still needs its layers

  void _tick(Duration _) {
    _frame.value++;
    if (!_settled && _now - _start >= _length) {
      _settled = true;
      (_target == 1 ? widget.onActivate : widget.onDeactivate)?.call();
    }
    // Nothing left to animate: stop asking for frames.
    if (mounted && _settled && (_target == 0 || _reduceMotion)) _ticker.stop();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = gyReduceMotionOf(context);
    if (_target == 1) _resume();
  }

  @override
  void didUpdateWidget(GyBorderBeam oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active != widget.active && _rotate != null) {
      _setActive(widget.active);
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _frame.dispose();
    _rotate?.dispose();
    _blob?.dispose();
    super.dispose();
  }

  BeamConfig _config({required bool dark}) {
    return BeamConfig(
      size: _size,
      variant: _variant,
      dark: dark,
      staticColors: widget.staticColors,
      duration: widget.duration == null
          ? null
          : widget.duration!.inMicroseconds / 1e6,
      borderRadius: _radius,
      brightness: widget.brightness,
      saturation: widget.saturation,
      hueRange: widget.hueRange,
      strength: widget.glowIntensity,
      tuning: widget.tuning,
      reduceMotion: _reduceMotion,
    );
  }

  _BeamPainter _painter({required bool behind, required bool dark}) =>
      _BeamPainter(
        state: this,
        behind: behind,
        config: _config(dark: dark),
      );

  @override
  Widget build(BuildContext context) {
    final theme = GyTheme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final ready = _rotate != null;
    Widget surface = widget.child;
    if (widget.wrap) {
      surface = Container(
        width: widget.width,
        height: widget.height,
        padding: widget.padding ?? const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: widget.surfaceColor ?? theme.colors.surface,
          borderRadius: BorderRadius.circular(_radius),
        ),
        clipBehavior: Clip.antiAlias,
        child: widget.child,
      );
    }

    return CustomPaint(
      painter: ready && _size == GyBeamSize.pulseOutside
          ? _painter(behind: true, dark: dark)
          : null,
      // A foreground painter doesn't take touches from the child.
      foregroundPainter: ready ? _painter(behind: false, dark: dark) : null,
      // The child is not repainted when only the beam moves.
      child: RepaintBoundary(child: surface),
    );
  }
}

class _BeamPainter extends CustomPainter {
  _BeamPainter({
    required this.state,
    required this.behind,
    required this.config,
  }) : super(repaint: state._frame);

  final _GyBorderBeamState state;
  final bool behind;
  final BeamConfig config;

  @override
  void paint(Canvas canvas, Size size) {
    final fade = state._fade;
    if (fade <= 0) return;

    // Reduce Motion: a still highlight instead of a travelling beam.
    if (state._still) {
      final beams = BeamLayers(_GyBeamAssets.spec!, config);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          Radius.circular(beams.radius),
        ).deflate(0.75),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = (config.dark ? Colors.white : Colors.black).withValues(
            alpha: 0.55 * fade,
          ),
      );
      return;
    }

    final layers = BeamLayers(
      _GyBeamAssets.spec!,
      config,
    ).build(size.width, size.height, _now, fade);

    for (final layer in layers) {
      if (layer.behind != behind) continue;
      final shader = layer.rotate ? state._rotate! : state._blob!;
      for (var i = 0; i < layer.floats.length; i++) {
        shader.setFloat(i, layer.floats[i]);
      }
      final box = Rect.fromLTWH(0, 0, layer.width, layer.height);

      canvas.save();
      if (layer.scaleX != 1 || layer.scaleY != 1) {
        canvas
          ..translate(size.width / 2, size.height / 2)
          ..scale(layer.scaleX, layer.scaleY)
          ..translate(-size.width / 2, -size.height / 2);
      }
      canvas.translate(-layer.pad, -layer.pad);
      if (layer.blur > 0) {
        canvas.saveLayer(
          box.inflate(layer.blur * 3),
          Paint()
            ..imageFilter = ui.ImageFilter.blur(
              sigmaX: layer.blur,
              sigmaY: layer.blur,
              tileMode: TileMode.decal,
            ),
        );
      }
      canvas.drawRect(box, Paint()..shader = shader);
      if (layer.blur > 0) canvas.restore();
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_BeamPainter old) => true;
}
