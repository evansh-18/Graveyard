import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../foundation/gy_radii.dart';
import '../foundation/gy_shape.dart';
import '../foundation/gy_springs.dart';
import '../foundation/gy_theme.dart';
import '../relics/gy_squircle_container.dart';
import 'border_beam/gy_beam_layers.dart';
import 'border_beam/gy_beam_types.dart';

/// The three glowing-border beam families.
enum GyBorderBeamType {
  /// Beam travels around the full squircle border.
  rotate,

  /// Beam travels along the bottom edge.
  line,

  /// Glow breathes in place.
  pulse,
}

/// Palette used by [GyBorderBeam].
///
/// [spectral] is the Graveyard default: a mono beam tinted with the theme
/// accent. The remaining values keep the original BorderBeamKit palettes.
enum GyBorderBeamColor { spectral, colorful, mono, ocean, sunset }

/// Animated squircle container with a glowing border beam.
///
/// Wraps [child] in a [GySquircleContainer] so the inner surface and the
/// travelling beam share Graveyard's continuous superellipse corners.
/// [type] selects rotate, line, or pulse. Colors, [strokeWidth],
/// [glowIntensity], [duration], and [radius] are customizable.
///
/// When [MediaQuery.disableAnimationsOf] is true, travelling beams freeze to a
/// still squircle outline. If fragment shaders cannot be loaded (headless
/// widget tests), a squircle stroke fallback is painted instead.
class GyBorderBeam extends StatefulWidget {
  const GyBorderBeam({
    super.key,
    required this.child,
    this.type = GyBorderBeamType.rotate,
    this.color,
    this.colorVariant = GyBorderBeamColor.spectral,
    this.strokeWidth,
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
    this.onActivate,
    this.onDeactivate,
  });

  /// Content placed inside the squircle surface.
  final Widget child;

  /// Beam family: rotate, line, or pulse.
  final GyBorderBeamType type;

  /// Accent used by the spectral palette. Defaults to [GyColors.accent].
  final Color? color;

  /// Palette. Defaults to Graveyard spectral violet.
  final GyBorderBeamColor colorVariant;

  /// Border stroke width in logical pixels. Defaults to the spec width.
  final double? strokeWidth;

  /// Glow strength from 0 to 1.
  final double glowIntensity;

  /// Cycle duration. Defaults to the spec timing for [type].
  final Duration? duration;

  /// Squircle corner radius. Defaults to [GyRadii.card].
  final double? radius;

  /// Fades the beam in or out.
  final bool active;

  /// Inner padding when [wrap] is true.
  final EdgeInsetsGeometry? padding;

  /// Optional width of the wrapped squircle.
  final double? width;

  /// Optional height of the wrapped squircle.
  final double? height;

  /// When true, wraps [child] in a [GySquircleContainer].
  final bool wrap;

  /// Uses the compact rotate preset (`sm`) instead of `md`.
  final bool compact;

  /// For [GyBorderBeamType.pulse], paints the glow outside the squircle.
  final bool pulseOutside;

  /// Fill of the wrapped [GySquircleContainer]. Defaults to surface.
  final Color? surfaceColor;

  /// Hue oscillation range in degrees for colourful palettes.
  final double hueRange;

  /// Called after the fade-in completes.
  final VoidCallback? onActivate;

  /// Called after the fade-out completes.
  final VoidCallback? onDeactivate;

  /// Loads shaders and the beam spec. Safe to call more than once.
  static Future<void> precache() => GyBeamAssets.load();

  @override
  State<GyBorderBeam> createState() => _GyBorderBeamState();
}

/// Shared shader and spec cache.
class GyBeamAssets {
  GyBeamAssets._();

  static Json? spec;
  static ui.FragmentProgram? rotate;
  static ui.FragmentProgram? blob;
  static bool shadersAvailable = false;
  static Future<void>? _loading;

  static const _shaderRotate = 'packages/graveyard/shaders/beam_rotate.frag';
  static const _shaderBlob = 'packages/graveyard/shaders/beam_blob.frag';
  static const _shaderRotateLocal = 'shaders/beam_rotate.frag';
  static const _shaderBlobLocal = 'shaders/beam_blob.frag';
  static const _specAsset = 'packages/graveyard/assets/beam-spec.json';
  static const _specAssetLocal = 'assets/beam-spec.json';

  /// Loads the spec and fragment programs. Failures leave a fallback path.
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
      shadersAvailable = rotate != null && blob != null;
    } catch (_) {
      rotate = null;
      blob = null;
      shadersAvailable = false;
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
  ui.FragmentShader? _rotate;
  ui.FragmentShader? _blob;

  double _from = 0, _target = 0, _start = 0, _length = 0;
  bool _settled = true;
  bool _reduceMotion = false;
  bool _assetsRequested = false;

  double get _fade {
    if (_length <= 0) {
      return _target;
    }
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
      case GyBorderBeamColor.spectral:
        return GyBeamColorVariant.spectral;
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

  @override
  void initState() {
    super.initState();
    _ensureAssets();
  }

  void _ensureAssets() {
    if (GyBeamAssets.spec != null && GyBeamAssets.shadersAvailable) {
      _ready();
      return;
    }
    if (_assetsRequested) {
      return;
    }
    _assetsRequested = true;
    GyBorderBeam.precache().then((_) {
      if (mounted) {
        setState(_ready);
      }
    });
  }

  void _ready() {
    if (GyBeamAssets.shadersAvailable) {
      _rotate ??= GyBeamAssets.rotate!.fragmentShader();
      _blob ??= GyBeamAssets.blob!.fragmentShader();
    }
    if (widget.active) {
      _setActive(true);
    }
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
    if (!_ticker.isActive) {
      _ticker.start();
    }
  }

  bool get _still => _reduceMotion && !_size.isPulse;

  void _tick(Duration _) {
    _frame.value++;
    if (!_settled && _now - _start >= _length) {
      _settled = true;
      (_target == 1 ? widget.onActivate : widget.onDeactivate)?.call();
    }
    if (mounted && _settled && (_target == 0 || _reduceMotion)) {
      _ticker.stop();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = gyReduceMotionOf(context);
    if (_target == 1) {
      _resume();
    }
  }

  @override
  void didUpdateWidget(GyBorderBeam oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active != widget.active) {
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

  BeamConfig _config(BuildContext context) {
    final theme = GyTheme.of(context);
    final accent = widget.color ?? theme.colors.accent;
    final radius = widget.radius ?? GyRadii.card;
    return BeamConfig(
      size: _size,
      variant: _variant,
      dark: theme.brightness == Brightness.dark,
      staticColors:
          widget.colorVariant == GyBorderBeamColor.spectral ||
          widget.colorVariant == GyBorderBeamColor.mono,
      duration: widget.duration == null
          ? null
          : widget.duration!.inMicroseconds / 1e6,
      borderRadius: radius,
      brightness: null,
      saturation: null,
      hueRange: widget.hueRange,
      strength: widget.glowIntensity,
      tuning: GyBeamTuning.none,
      reduceMotion: _reduceMotion,
      strokeWidth: widget.strokeWidth,
      tint: widget.colorVariant == GyBorderBeamColor.spectral
          ? [accent.r, accent.g, accent.b]
          : null,
    );
  }

  _BeamPainter _painter({
    required bool behind,
    required BeamConfig config,
    required Color fallback,
  }) {
    return _BeamPainter(
      state: this,
      behind: behind,
      config: config,
      fallback: fallback,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = GyTheme.of(context);
    final colors = theme.colors;
    final radius = widget.radius ?? GyRadii.card;
    final accent = widget.color ?? colors.accent;
    final config = _config(context);
    Widget surface = widget.child;
    if (widget.wrap) {
      surface = GySquircleContainer(
        width: widget.width,
        height: widget.height,
        radius: radius,
        padding: widget.padding ?? const EdgeInsets.all(20),
        color: widget.surfaceColor ?? colors.surface,
        child: widget.child,
      );
    } else {
      surface = gyClipSquircle(radius: radius, child: surface);
    }

    final paintBehind = widget.active &&
        widget.type == GyBorderBeamType.pulse &&
        widget.pulseOutside;

    // Bloom and pulse-outside glow paint past the squircle. Pad the layout so
    // clipping ancestors (scroll views, gallery panels) do not cut the beam.
    final glowPad = paintBehind
        ? 36.0
        : (widget.type == GyBorderBeamType.pulse ? 16.0 : 20.0);

    return Padding(
      padding: EdgeInsets.all(glowPad),
      child: CustomPaint(
        painter: paintBehind
            ? _painter(behind: true, config: config, fallback: accent)
            : null,
        foregroundPainter: _painter(
          behind: false,
          config: config,
          fallback: accent,
        ),
        child: RepaintBoundary(child: surface),
      ),
    );
  }
}

class _BeamPainter extends CustomPainter {
  _BeamPainter({
    required this.state,
    required this.behind,
    required this.config,
    required this.fallback,
  }) : super(repaint: state._frame);

  final _GyBorderBeamState state;
  final bool behind;
  final BeamConfig config;
  final Color fallback;

  @override
  void paint(Canvas canvas, Size size) {
    final fade = state._fade;
    if (fade <= 0 || size.isEmpty) {
      return;
    }

    final radius = config.borderRadius ?? 30;
    final stroke = config.strokeWidth ?? 1.5;

    if (state._still ||
        GyBeamAssets.spec == null ||
        state._rotate == null ||
        state._blob == null) {
      if (!behind) {
        _paintSquircleStroke(
          canvas,
          size,
          radius: radius,
          strokeWidth: stroke,
          color: fallback.withValues(alpha: 0.7 * fade),
        );
      }
      return;
    }

    final layers = BeamLayers(
      GyBeamAssets.spec!,
      config,
    ).build(size.width, size.height, _now, fade);

    for (final layer in layers) {
      if (layer.behind != behind) {
        continue;
      }
      final shader = layer.rotate ? state._rotate! : state._blob!;
      for (var i = 0; i < layer.floats.length; i++) {
        shader.setFloat(i, layer.floats[i]);
      }
      final box = Rect.fromLTWH(0, 0, layer.width, layer.height);

      canvas.save();
      _clipToSquircle(
        canvas,
        size,
        radius: radius + layer.pad,
        inflate: layer.pad + layer.blur * 3 + 2,
      );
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
      if (layer.blur > 0) {
        canvas.restore();
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_BeamPainter oldDelegate) => true;
}

void _clipToSquircle(
  Canvas canvas,
  Size size, {
  required double radius,
  required double inflate,
}) {
  final rect = (Offset.zero & size).inflate(inflate);
  final r = math.max(radius + inflate, 0.0);
  canvas.clipPath(
    Path()
      ..addRSuperellipse(
        RSuperellipse.fromRectAndRadius(rect, Radius.circular(r)),
      ),
  );
}

void _paintSquircleStroke(
  Canvas canvas,
  Size size, {
  required double radius,
  required double strokeWidth,
  required Color color,
}) {
  final rect = (Offset.zero & size).deflate(strokeWidth / 2);
  if (rect.isEmpty) {
    return;
  }
  canvas.drawPath(
    Path()
      ..addRSuperellipse(
        RSuperellipse.fromRectAndRadius(
          rect,
          Radius.circular(math.max(radius - strokeWidth / 2, 0)),
        ),
      ),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = color,
  );
}
