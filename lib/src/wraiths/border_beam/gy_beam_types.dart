/// `sm`, `md` and `line` travel; the pulse types breathe in place.
enum GyBeamSize {
  sm('sm'),
  md('md'),
  line('line'),
  pulseOutside('pulse-outside'),
  pulseInner('pulse-inner');

  const GyBeamSize(this.key);
  final String key;

  bool get isPulse => this == pulseOutside || this == pulseInner;
}

enum GyBeamColorVariant { colorful, mono, ocean, sunset }

/// Dials a beam's strength up or down without replacing the effect.
class GyBeamTuning {
  /// Creates a tuning set. Defaults leave the original beam unchanged.
  const GyBeamTuning({
    this.glowBoost = 1,
    this.strokeOpacity = 1,
    this.innerOpacity = 1,
    this.bloomOpacity = 1,
    this.coreBlur,
    this.bloomBlur,
    this.glowBrightness,
    this.glowSaturate,
    this.innerSizeScale = 1,
  });

  /// Multiplier applied to pulse-outside glow scale.
  final double glowBoost;

  /// Multiplier applied to the stroke layer opacity.
  final double strokeOpacity;

  /// Multiplier applied to the inner glow opacity.
  final double innerOpacity;

  /// Multiplier applied to the bloom layer opacity.
  final double bloomOpacity;

  /// Optional override for the pulse-outside core blur radius.
  final double? coreBlur;

  /// Optional override for the bloom blur radius.
  final double? bloomBlur;

  /// Optional brightness used by the pulse-outside glow filter.
  final double? glowBrightness;

  /// Optional saturation used by the pulse-outside glow filter.
  final double? glowSaturate;

  /// Scale applied to pulse-inner blob sizes.
  final double innerSizeScale;

  /// Tuning that leaves the original beam unchanged.
  static const none = GyBeamTuning();
}
