// Turns (spec, options, size, time) into the list of shader layers to draw.
// Plain Dart with no Flutter imports, so it can be tested on its own.
// Port of BorderBeamKit (c) 2026 Jakub Antalik, MIT. See LICENSE_THIRD_PARTY.
import 'dart:math' as math;

import 'gy_beam_types.dart';

typedef Json = Map<String, dynamic>;

class BeamConfig {
  const BeamConfig({
    required this.size,
    required this.variant,
    required this.dark,
    required this.staticColors,
    required this.duration,
    required this.borderRadius,
    required this.brightness,
    required this.saturation,
    required this.hueRange,
    required this.strength,
    required this.tuning,
    required this.reduceMotion,
    this.strokeWidth,
    this.tint,
  });

  final GyBeamSize size;
  final GyBeamColorVariant variant;
  final bool dark, staticColors, reduceMotion;
  final double? duration, borderRadius, brightness, saturation, strokeWidth;
  final double hueRange, strength;
  final GyBeamTuning tuning;

  /// Optional RGB tint in 0..1. Used by the spectral Graveyard default.
  final List<double>? tint;
}

/// One shader pass. Coordinates are local to the layer's own box.
class BeamLayer {
  const BeamLayer({
    required this.rotate,
    required this.floats,
    required this.width,
    required this.height,
    this.pad = 0,
    this.blur = 0,
    this.behind = false,
    this.scaleX = 1,
    this.scaleY = 1,
  });

  /// Which of the two shaders draws it.
  final bool rotate;
  final List<double> floats;
  final double width, height;

  /// How far the box extends past the element on every side.
  final double pad;
  final double blur;

  /// Painted behind the child (pulse-outside glow).
  final bool behind;
  final double scaleX, scaleY;
}

double _n(Object? v) => (v! as num).toDouble();
Json _m(Object? v) => v! as Json;
List<dynamic> _l(Object? v) => v! as List<dynamic>;

/// r, g, b, a in 0..1 from "rgb()", "rgba()" or "transparent".
List<double> _rgba(Object? css) {
  final s = (css! as String).trim();
  if (!s.startsWith('rgb')) return const [0, 0, 0, 0];
  final n = s
      .substring(s.indexOf('(') + 1, s.length - 1)
      .split(',')
      .map((e) => double.parse(e.trim()))
      .toList();
  return [n[0] / 255, n[1] / 255, n[2] / 255, n.length > 3 ? n[3] : 1];
}

/// "33% -7.4%" or "70px 40px" as two numbers.
List<double> _pair(Object? v) => (v! as String)
    .split(' ')
    .map((e) => double.parse(e.replaceAll('%', '').replaceAll('px', '')))
    .toList();

double _pingPong(double phase) => (1 - math.cos(2 * math.pi * phase)) / 2;

/// CSS cubic-bezier(), y for a given x.
double cubicBezier(double x1, double y1, double x2, double y2, double x) {
  if (x <= 0) return 0;
  if (x >= 1) return 1;
  var lo = 0.0, hi = 1.0, t = x;
  for (var i = 0; i < 12; i++) {
    final mt = 1 - t;
    final bx = 3 * mt * mt * t * x1 + 3 * mt * t * t * x2 + t * t * t;
    if (bx < x) {
      lo = t;
    } else {
      hi = t;
    }
    t = (lo + hi) / 2;
  }
  final mt = 1 - t;
  return 3 * mt * mt * t * y1 + 3 * mt * t * t * y2 + t * t * t;
}

double _keyframes(Object? table, double p, {required bool ease}) {
  final rows = _l(table).map((r) => _l(r).map(_n).toList()).toList();
  final pct = p * 100;
  if (pct <= rows.first[0]) return rows.first[1];
  for (var i = 1; i < rows.length; i++) {
    final a = rows[i - 1], b = rows[i];
    if (pct <= b[0]) {
      var f = b[0] > a[0] ? (pct - a[0]) / (b[0] - a[0]) : 1.0;
      if (ease) f = cubicBezier(0.42, 0, 0.58, 1, f);
      return a[1] + (b[1] - a[1]) * f;
    }
  }
  return rows.last[1];
}

/// hue-rotate, then brightness, then saturate (W3C filter matrices).
List<double> _colorMatrix(double hue, double brightness, double s) {
  final rad = hue * math.pi / 180;
  final c = math.cos(rad), sn = math.sin(rad);
  final h = [
    0.213 + c * 0.787 - sn * 0.213, 0.715 - c * 0.715 - sn * 0.715,
    0.072 - c * 0.072 + sn * 0.928, //
    0.213 - c * 0.213 + sn * 0.143, 0.715 + c * 0.285 + sn * 0.140,
    0.072 - c * 0.072 - sn * 0.283, //
    0.213 - c * 0.213 - sn * 0.787, 0.715 - c * 0.715 + sn * 0.715,
    0.072 + c * 0.928 + sn * 0.072,
  ];
  final m = [
    0.213 + 0.787 * s, 0.715 - 0.715 * s, 0.072 - 0.072 * s, //
    0.213 - 0.213 * s, 0.715 + 0.285 * s, 0.072 - 0.072 * s, //
    0.213 - 0.213 * s, 0.715 - 0.715 * s, 0.072 + 0.928 * s,
  ];
  return [
    for (var row = 0; row < 3; row++)
      for (var col = 0; col < 3; col++)
        brightness *
            (m[row * 3] * h[col] +
                m[row * 3 + 1] * h[3 + col] +
                m[row * 3 + 2] * h[6 + col]),
  ];
}

const _identity = <double>[1, 0, 0, 0, 1, 0, 0, 0, 1];

List<double> _padded(List<double> v, int length) {
  assert(v.length <= length, 'too many values for the shader');
  return [...v, for (var i = v.length; i < length; i++) 0.0];
}

/// A 14-float blob record from up to four (position, alpha) stops.
List<double> _stopBlob(
  double rx,
  double ry,
  double cx,
  double cy,
  List<double> rgb,
  List<List<double>> stops, {
  double vertical = 0,
}) {
  final a0 = stops[0][1];
  var p1 = 1 / 3, a1 = a0 * 2 / 3, p2 = 2 / 3, a2 = a0 / 3, p3 = 1.0;
  if (stops.length == 2) {
    final end = stops[1][0];
    p1 = end / 3;
    p2 = 2 * end / 3;
    p3 = end;
  } else if (stops.length == 3) {
    p1 = stops[1][0];
    a1 = stops[1][1];
    p3 = stops[2][0];
    p2 = (p1 + p3) / 2;
    a2 = a1 / 2;
  } else if (stops.length >= 4) {
    p1 = stops[1][0];
    a1 = stops[1][1];
    p2 = stops[2][0];
    a2 = stops[2][1];
    p3 = stops[3][0];
  }
  return [
    rx, ry, cx, cy, //
    rgb[0], rgb[1], rgb[2], a0, //
    p1, a1, p2, a2, //
    p3, vertical,
  ];
}

/// Plain `color → transparent` blob.
List<double> _simpleBlob(
  double rx,
  double ry,
  double cx,
  double cy,
  List<double> rgb,
  double a, {
  double end = 1,
  double vertical = 0,
}) => [
  rx, ry, cx, cy, //
  rgb[0], rgb[1], rgb[2], a, //
  end / 3, a * 2 / 3, 2 * end / 3, a / 3, //
  end, vertical,
];

class BeamLayers {
  BeamLayers(this.spec, this.config);

  final Json spec;
  final BeamConfig config;

  Json get _defaults => _m(spec['defaults']);
  String get _theme => config.dark ? 'dark' : 'light';
  Json get _themeConfig =>
      _m(_m(_m(spec['sizeThemePresets'])[config.size.key])[_theme]);
  Json get _sizeConfig => _m(_m(spec['sizePresets'])[config.size.key]);
  double get radius => config.borderRadius ?? _n(_sizeConfig['borderRadius']);
  double get _borderWidth =>
      config.strokeWidth ?? _n(_sizeConfig['borderWidth']);
  double get _brightness =>
      config.brightness ??
      (_themeConfig['brightness'] as num?)?.toDouble() ??
      _n(_defaults['brightnessFallback']);
  double get _saturation => config.saturation ?? _n(_themeConfig['saturation']);
  bool get _spectral => config.variant == GyBeamColorVariant.spectral;
  bool get _mono => config.variant == GyBeamColorVariant.mono;
  bool get _static => _mono || _spectral || config.staticColors;
  double get _monoMul => _mono ? _n(_defaults['monoOpacityMultiplier']) : 1;
  String get _variant => _mono
      ? 'mono'
      : (_spectral ? 'colorful' : config.variant.name);

  List<double> _tint(List<double> rgba) {
    final tint = config.tint;
    if (!_spectral || tint == null) {
      return rgba;
    }
    // Recolor vivid source blobs toward the Graveyard accent while keeping
    // enough of the original luminance that the travelling highlight stays bright.
    const mix = 0.78;
    final lum = 0.2126 * rgba[0] + 0.7152 * rgba[1] + 0.0722 * rgba[2];
    final lift = 0.55 + 0.45 * lum;
    return [
      (rgba[0] * (1 - mix) + tint[0] * lift * mix).clamp(0.0, 1.0),
      (rgba[1] * (1 - mix) + tint[1] * lift * mix).clamp(0.0, 1.0),
      (rgba[2] * (1 - mix) + tint[2] * lift * mix).clamp(0.0, 1.0),
      rgba[3],
    ];
  }
  double _duration(String family) =>
      config.duration ?? _n(_m(_defaults['duration'])[family]);
  double get _strength => config.strength.clamp(0.0, 1.0);

  /// Layers in paint order for an element of [w] x [h] at time [t] seconds.
  List<BeamLayer> build(double w, double h, double t, double fade) {
    if (w <= 0 || h <= 0 || fade <= 0) return const [];
    return switch (config.size) {
      GyBeamSize.sm || GyBeamSize.md => _rotate(w, h, t, fade),
      GyBeamSize.line => _line(w, h, t, fade),
      _ => _pulse(w, h, config.reduceMotion ? 0 : t, fade),
    };
  }

  // ── Travelling beam (sm, md) ──

  List<BeamLayer> _rotate(double w, double h, double t, double fade) {
    final r = _m(spec['rotate']);
    final palettes = _m(spec['palettes']);
    final small = config.size == GyBeamSize.sm;

    List<double> stops(Object? list) => [
      for (final s in _l(list)) ...[_n(_l(s)[0]) / 100, _n(_l(s)[1])],
    ];

    List<double> blobs(Object? list, {double scale = 1, double? alpha}) => [
      for (final b in _l(list).map(_m))
        ...() {
          final c = _tint(_rgba(b['color']));
          final pos = _pair(b['pos']);
          final size = _pair(b['size']);
          return [
            scale == 1 ? size[0] : (size[0] * scale).roundToDouble(),
            scale == 1 ? size[1] : (size[1] * scale).roundToDouble(),
            pos[0] / 100,
            pos[1] / 100,
            c[0],
            c[1],
            c[2],
            alpha ?? c[3],
          ];
        }(),
    ];

    final List<double> strokeBlobs, innerBlobs;
    if (small) {
      final p = _m(_m(palettes['small'])[_variant]);
      strokeBlobs = blobs(p['border']);
      innerBlobs = blobs(p['inner']);
    } else {
      final p = _m(_m(palettes['border'])[_variant]);
      final d = _m(r['innerGradientDerivation']);
      strokeBlobs = blobs(p['border']);
      innerBlobs = blobs(
        p['border'],
        scale: _n(d['sizeScale']),
        alpha: _n(d[_mono ? 'monoAlpha' : 'alpha']),
      );
    }

    final angle = (t / _duration('rotate')) % 1;
    final range = config.hueRange;
    final hue = _static
        ? 0.0
        : -range +
              2 * range * _pingPong(t / _n(_defaults['rotateHueShiftPeriod']));
    final matrix = _static
        ? _identity
        : _colorMatrix(hue, _brightness, _saturation);
    final bloomMatrix = _colorMatrix(0, _brightness, _saturation);
    final base = fade * _strength * _monoMul;
    final mask = stops(r['beamMaskStops']);
    final shadow = _rgba(_themeConfig['innerShadow']);

    BeamLayer layer({
      required int kind,
      required List<double> blobs,
      required List<double> bg,
      required List<double> mask,
      required List<double> matrix,
      required double opacity,
      double edge = 0,
      bool shadowed = false,
      double blur = 0,
    }) {
      final a = shadowed ? shadow[3] : 0.0;
      return BeamLayer(
        rotate: true,
        width: w,
        height: h,
        blur: blur,
        floats: [
          w, h, angle, radius, //
          _borderWidth, kind.toDouble(), edge, opacity, //
          blobs.length / 8, bg.length / 2, mask.length / 2,
          config.dark ? 0 : 1, //
          shadow[0] * a, shadow[1] * a, shadow[2] * a, a, //
          shadowed ? _n(_m(r['innerShadowBlur'])[small ? 'sm' : 'md']) : 0, //
          ...matrix,
          ..._padded(blobs, 72),
          ..._padded(bg, 26),
          ..._padded(mask, 20),
        ],
      );
    }

    return [
      layer(
        kind: 1,
        blobs: innerBlobs,
        bg: const [],
        mask: small ? stops(r['smallMaskStops']) : mask,
        matrix: matrix,
        opacity: base * _n(_themeConfig['innerOpacity']),
        edge: small ? 0 : _n(r['innerEdgeMaskPx']),
        shadowed: true,
      ),
      layer(
        kind: 0,
        blobs: strokeBlobs,
        bg: stops(_m(r['whiteGradientStops'])[_theme]),
        mask: mask,
        matrix: matrix,
        opacity: base * _n(_themeConfig['strokeOpacity']),
      ),
      layer(
        kind: 2,
        blobs: const [],
        bg: stops(_m(r['bloomGradientStops'])[_theme]),
        mask: const [],
        matrix: bloomMatrix,
        opacity: base * _n(_themeConfig['bloomOpacity']),
        blur: _n(r['bloomBlurPx']),
      ),
    ];
  }

  // ── Blob layer shared by the line and pulse types ──

  BeamLayer _blobLayer({
    required double w,
    required double h,
    required double radius,
    required int geom,
    required List<double> blobs, // 14 floats each
    required List<double> matrix,
    required double opacity,
    double borderWidth = 1,
    double edge = 0,
    bool wrap = false,
    List<double>? radial, // cx, cy, rx, ry, midPos, midAlpha
    double pad = 0,
    double blur = 0,
    bool behind = false,
    double scaleX = 1,
    double scaleY = 1,
  }) {
    final count = blobs.length ~/ 14;
    return BeamLayer(
      rotate: false,
      width: w,
      height: h,
      pad: pad,
      blur: blur,
      behind: behind,
      scaleX: scaleX,
      scaleY: scaleY,
      floats: [
        w, h, radius, borderWidth, //
        geom.toDouble(), edge, wrap ? 1 : 0, opacity, //
        count.toDouble(), radial == null ? 0 : 1,
        radial?[4] ?? 0, radial?[5] ?? 0, //
        ...radial?.sublist(0, 4) ?? const [0, 0, 1, 1],
        ...matrix,
        ..._padded([
          for (var i = 0; i < count; i++) ...[
            ...blobs.sublist(i * 14, i * 14 + 14),
            0,
            0,
          ],
        ], 208),
      ],
    );
  }

  // ── Bottom-edge beam (line) ──

  List<BeamLayer> _line(double w, double h, double t, double fade) {
    final line = _m(spec['line']);
    final k = _m(line['keyframes']);
    final scale = _m(k['durationScale']);
    final travel = _m(k['travel']);
    final duration = _duration('line');
    double cycle(String key) => (t / (duration * _n(scale[key]))) % 1;

    final x = _keyframes(travel['x'], cycle('travel'), ease: false);
    final wm = _keyframes(travel['w'], cycle('travel'), ease: false);
    final hm = _keyframes(k['breathe'], cycle('breathe'), ease: true);
    final spike = _keyframes(k['spike'], cycle('spike'), ease: true);
    final spike2 = _keyframes(k['spike2'], cycle('spike2'), ease: true);
    final edge = _keyframes(k['edgeFade'], cycle('edgeFade'), ease: false);

    double mult(Object? name) => switch (name) {
      'spike' => spike,
      'spike2' => spike2,
      'inv-spike' => 2 - spike,
      'inv-spike2' => 2 - spike2,
      'h' => hm,
      'w' => wm,
      _ => 1,
    };

    final range = math.min(config.hueRange, _n(_defaults['lineHueRangeCap']));
    final bloomRange = range + _n(_defaults['lineBloomHueRangeBonus']);
    double hue(double r, String period) =>
        -r + 2 * r * _pingPong(t / _n(_defaults[period]));
    final matrix = _static
        ? _identity
        : _colorMatrix(
            hue(range, 'rotateHueShiftPeriod'),
            _brightness,
            _saturation,
          );
    final bloomMatrix = _static
        ? _identity
        : _colorMatrix(
            hue(bloomRange, 'lineBloomHueShiftPeriod'),
            _brightness,
            _saturation,
          );

    final bx = x * w;
    final base = fade * edge * _strength;

    List<double> radial(String key) {
      final m = _m(line[key]);
      final soft = _l(m['softStop']);
      return [
        bx, h, _n(m['w']) * wm, _n(m['h']) * hm, //
        _n(soft[0]) / 100, _n(soft[1]),
      ];
    }

    final palettes = _m(spec['palettes']);

    final stroke = <double>[];
    final highlight = _m(_m(line['whiteHighlight'])[_theme]);
    final c = (highlight['onBlack'] as bool? ?? false) ? 0.0 : 1.0;
    final highlightRgb = _tint([c, c, c, 1]).sublist(0, 3);
    stroke.addAll(
      _stopBlob(
        _n(highlight['w']) * wm,
        _n(highlight['h']) * hm,
        bx,
        h + _n(highlight['yOffset']),
        highlightRgb,
        [
          for (final s in _l(highlight['stops']))
            [_n(_l(s)[0]) / 100, _n(_l(s)[1])],
        ],
      ),
    );
    for (final e in _l(_m(_m(palettes['line'])[_variant])[_theme]).map(_m)) {
      final color = _tint(_rgba(e['color']));
      stroke.addAll(
        _simpleBlob(
          _n(e['sizeW']) * wm,
          _n(e['sizeH']) * hm,
          bx + _n(e['offsetX']),
          h + _n(e['offsetY']),
          color,
          color[3],
        ),
      );
    }

    final inner = <double>[];
    for (final e in _l(_m(palettes['lineInner'])[_variant]).map(_m)) {
      final color = _tint(_rgba(e['color']));
      inner.addAll(
        _simpleBlob(
          _n(e['sizeW']) * wm,
          _n(e['sizeH']) * hm,
          bx + _n(e['offsetX']),
          h - _n(e['offsetY']).abs(),
          color,
          color[3],
        ),
      );
    }

    final bloom = <double>[];
    final gradients = _l(_m(_m(line['bloomGradients'])[_variant])[_theme]);
    for (final g in gradients.map(_m)) {
      final xPct = (g['xPct'] as num?)?.toDouble();
      final gw = _m(g['w']), gh = _m(g['h']);
      final stops = _l(g['stops']).map(_m).toList();
      bloom.addAll(
        _stopBlob(
          _n(gw['base']) * mult(gw['mult']),
          _n(gh['base']) * mult(gh['mult']),
          xPct == null ? bx : xPct / 100 * w,
          h + _n(g['yOffPx']),
          _tint([
            for (final key in ['r', 'g', 'b']) _n(stops[0][key]) / 255,
            1,
          ]).sublist(0, 3),
          [
            for (final s in stops) [_n(s['pos']), _n(s['a'])],
          ],
        ),
      );
    }

    return [
      _blobLayer(
        w: w,
        h: h,
        radius: radius,
        borderWidth: _borderWidth,
        geom: 1,
        edge: _n(_m(spec['rotate'])['innerEdgeMaskPx']),
        wrap: true,
        radial: radial('beamMaskEllipse'),
        blobs: inner,
        matrix: matrix,
        opacity: base * _n(_themeConfig['innerOpacity']),
      ),
      _blobLayer(
        w: w,
        h: h,
        radius: radius,
        borderWidth: _borderWidth,
        geom: 0,
        wrap: true,
        radial: radial('beamMaskEllipse'),
        blobs: stroke,
        matrix: matrix,
        opacity: base * _n(_themeConfig['strokeOpacity']),
      ),
      _blobLayer(
        w: w,
        h: h,
        radius: radius,
        borderWidth: _borderWidth,
        geom: 1,
        wrap: true,
        radial: radial('bloomMaskEllipse'),
        blobs: bloom,
        matrix: bloomMatrix,
        opacity: base * _n(_themeConfig['bloomOpacity']),
        blur: _static
            ? (_mono ? _n(line['monoBloomExtraBlurPx']) : 0)
            : _n(line['bloomBlurPx']),
      ),
    ];
  }

  // ── Breathing glow (pulse) ──

  List<BeamLayer> _pulse(double w, double h, double t, double fade) {
    final pulse = _m(spec['pulse']);
    final outside = config.size == GyBeamSize.pulseOutside;
    final section = _m(_m(pulse[outside ? 'outside' : 'inner'])[_theme]);
    final tuning = config.tuning;
    final durationScale = (config.duration ?? _duration('pulse')) / 2.3;

    final osc = <String, double>{
      for (final o in _l(section['oscillators']).map(_m))
        o['prop'] as String:
            _n(o['a']) +
            (_n(o['b']) - _n(o['a'])) *
                _pingPong(
                  (t - _n(o['delay']) * durationScale) /
                      (_n(o['period']) * durationScale),
                ),
    };

    final period = _n(_m(pulse['huePeriod'])[config.size.key] ?? 16);
    final hue = (_static || config.reduceMotion) ? 0.0 : (t / period) % 1 * 360;
    final matrix = _colorMatrix(hue, _brightness, _saturation);
    final glowMatrix = _colorMatrix(
      hue,
      tuning.glowBrightness ?? _brightness,
      tuning.glowSaturate ?? _saturation,
    );
    final base = fade * _strength * _monoMul;
    final oc = _m(pulse['outsideConstants']);
    final palette = _l(
      _m(_m(_m(spec['palettes'])['border'])[_variant])['border'],
    ).map(_m).toList();

    final ringMap = _l(pulse['ringMap']).map(_m).toList();
    final ring = [
      for (var i = 0; i < palette.length; i++)
        _Blob(
          ringMap[i]['region'] as int,
          ringMap[i]['quad'] as String,
          _pair(palette[i]['size'])[0],
          _pair(palette[i]['size'])[1],
          _pair(palette[i]['pos'])[0] / 100,
          _pair(palette[i]['pos'])[1] / 100,
          _tint(_rgba(palette[i]['color'])),
        ),
    ];

    List<_Blob> table(String key) => [
      for (final e in _l(pulse[key]).map(_m))
        () {
          final src = palette[e['ci'] as int];
          final pos = _pair(src['pos']);
          double frac(Object? v, double fallback) => v == null
              ? fallback / 100
              : double.parse((v as String).replaceAll('%', '')) / 100;
          return _Blob(
            e['region'] as int,
            e['quad'] as String,
            _n(e['w']),
            _n(e['h']),
            frac(e['x'], pos[0]),
            frac(e['y'], pos[1]),
            _tint(_rgba(src['color'])),
          );
        }(),
    ];

    List<double> live(
      List<_Blob> defs,
      double bw,
      double bh,
      double sx,
      double sy,
    ) => [
      for (final d in defs)
        ...() {
          double o(String key, double fallback) =>
              d.region > 0 ? osc['$key${d.region}'] ?? fallback : fallback;
          final grow = d.region > 0 ? osc['bgh'] ?? 1.0 : 1.0;
          final quad = osc['bop-${d.quad}'] ?? 1.0;
          final alpha = d.region == 0 ? d.color[3] * quad : quad;
          final edgeX = math.max(math.min(d.x, 1 - d.x) * bw, 0.0);
          final edgeY = math.max(math.min(d.y, 1 - d.y) * bh, 0.0);
          return _simpleBlob(
            d.w * o('bw', 1) * sx,
            d.h * o('bh', 1) * grow * sy,
            d.x * bw + o('bx', 0),
            d.y * bh + o('by', 0),
            d.color,
            alpha,
            end: d.fadeEnd,
            vertical: edgeX < edgeY ? 1 : 0,
          );
        }(),
    ];

    List<double> bloom(double bw, double bh, double sx, double sy) {
      final a = _n(section['frozenBloomAlpha']);
      return [
        for (final d in table(outside ? 'outerBloom' : 'innerBloom'))
          ..._stopBlob(d.w * sx, d.h * sy, d.x * bw, d.y * bh, d.color, [
            [0, a],
            [1, 0],
          ]),
      ];
    }

    final strokeOpacity =
        base * _n(_themeConfig['strokeOpacity']) * tuning.strokeOpacity;
    final innerOpacity =
        base * _n(_themeConfig['innerOpacity']) * tuning.innerOpacity;
    final bloomOpacity =
        base * _n(_themeConfig['bloomOpacity']) * tuning.bloomOpacity;

    if (outside) {
      final clamp = _m(oc['scaleClamp']);
      final ref = _m(oc['referenceSize']);
      double glow(double v, Object? r) =>
          (v / _n(r)).clamp(_n(clamp['min']), _n(clamp['max'])) *
          tuning.glowBoost;
      final sx = glow(w, ref['w']), sy = glow(h, ref['h']);
      final corePad = _n(oc['coreInsetPx']);
      final bloomPad = _n(oc['bloomInsetPx']);
      final scale = _m(oc['glowScale']);
      final core = table('outerCore');
      double themed(String key) => _n(_m(oc[key])[_theme]);
      final bw = w + bloomPad * 2, bh = h + bloomPad * 2;
      final cw = w + corePad * 2, ch = h + corePad * 2;
      return [
        _blobLayer(
          w: bw,
          h: bh,
          pad: bloomPad,
          radius: radius + bloomPad,
          geom: 1,
          blobs: bloom(bw, bh, sx, sy),
          matrix: glowMatrix,
          opacity: bloomOpacity,
          blur: tuning.bloomBlur ?? themed('bloomBlurPx'),
          behind: true,
          scaleX: _n(scale['x']),
          scaleY: _n(scale['y']),
        ),
        _blobLayer(
          w: cw,
          h: ch,
          pad: corePad,
          radius: radius + corePad,
          geom: 1,
          blobs: live(core, cw, ch, sx, sy),
          matrix: glowMatrix,
          opacity: innerOpacity,
          blur: tuning.coreBlur ?? themed('glowBlurPx'),
          behind: true,
          scaleX: _n(scale['x']),
          scaleY: _n(scale['y']),
        ),
        _blobLayer(
          w: w,
          h: h,
          radius: radius,
          geom: 0,
          blobs: live(core, w, h, sx, sy),
          matrix: matrix,
          opacity: strokeOpacity,
        ),
      ];
    }

    final sizes = _l(pulse['innerSizes']);
    final accent = _m(pulse['innerCornerAccent']);
    final channel = config.dark ? 1.0 : 0.0;
    final corner = [channel, channel, channel, _n(_m(accent['alpha'])[_theme])];
    final innerDefs = [
      for (var i = 0; i < ring.length; i++)
        _Blob(
          ring[i].region,
          ring[i].quad,
          _n(_l(sizes[i])[0]),
          _n(_l(sizes[i])[1]),
          ring[i].x,
          ring[i].y,
          ring[i].color,
        ),
      for (final (x, y, quad) in const [
        (0.0, 0.0, 'tl'),
        (1.0, 0.0, 'tr'),
        (0.0, 1.0, 'bl'),
        (1.0, 1.0, 'br'),
      ])
        _Blob(
          0,
          quad,
          _n(accent['sizePx']),
          _n(accent['sizePx']),
          x,
          y,
          corner,
          _n(accent['fadeStop']) / 100,
        ),
    ];

    return [
      _blobLayer(
        w: w,
        h: h,
        radius: radius,
        borderWidth: _borderWidth,
        geom: 1,
        edge: _n(_m(spec['rotate'])['innerEdgeMaskPx']),
        wrap: true,
        blobs: live(
          innerDefs,
          w,
          h,
          tuning.innerSizeScale,
          tuning.innerSizeScale,
        ),
        matrix: matrix,
        opacity: innerOpacity,
      ),
      _blobLayer(
        w: w,
        h: h,
        radius: radius,
        borderWidth: _borderWidth,
        geom: 0,
        blobs: live(ring, w, h, 1, 1),
        matrix: matrix,
        opacity: strokeOpacity,
      ),
      _blobLayer(
        w: w,
        h: h,
        radius: radius,
        borderWidth: _borderWidth,
        geom: 0,
        blobs: bloom(w, h, 1, 1),
        matrix: matrix,
        opacity: bloomOpacity,
        blur: tuning.bloomBlur ?? _n(pulse['innerBloomBlurPx']),
      ),
    ];
  }
}

class _Blob {
  const _Blob(
    this.region,
    this.quad,
    this.w,
    this.h,
    this.x,
    this.y,
    this.color, [
    this.fadeEnd = 1,
  ]);

  final int region; // 0 = static corner accent
  final String quad;
  final double w, h, x, y, fadeEnd;
  final List<double> color;
}
