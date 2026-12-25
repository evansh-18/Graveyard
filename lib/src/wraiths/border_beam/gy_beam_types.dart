/// Internal beam size keys matching the BorderBeamKit spec.
///
/// Public [GyBorderBeamType] maps onto these families:
/// rotate → [md] (or [sm] when compact), line → [line], pulse → [pulseInner]
/// (or [pulseOutside]).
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

/// Palette used to colour the travelling blobs.
enum GyBeamColorVariant { spectral, colorful, mono, ocean, sunset }

/// Dials a beam's strength up or down without replacing the effect.
class GyBeamTuning {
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

  final double glowBoost, strokeOpacity, innerOpacity, bloomOpacity;
  final double? coreBlur, bloomBlur, glowBrightness, glowSaturate;
  final double innerSizeScale;

  static const none = GyBeamTuning();
}
