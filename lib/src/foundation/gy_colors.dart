import 'package:flutter/painting.dart';

/// Semantic status tones used by badges, avatars, chips, and list tiles.
enum GyTone { accent, success, warning, error, neutral }

/// Dark-first color tokens for Graveyard UI.
///
/// Values match the Relics visual spec: canvas, layered surfaces, hairlines,
/// spectral violet accent, and semantic status colors.
class GyColors {
  const GyColors({
    required this.canvas,
    required this.surface,
    required this.raised,
    required this.neutral,
    required this.hairline,
    required this.hairlineStrong,
    required this.text,
    required this.textSecondary,
    required this.textFaint,
    required this.accent,
    required this.accentLight,
    required this.accentTint,
    required this.accentBorder,
    required this.accentSoft,
    required this.success,
    required this.warning,
    required this.error,
    required this.onAccent,
    required this.disabledFill,
    required this.disabledText,
    required this.disabledIcon,
    required this.chipDisabledText,
    required this.avatarRing,
    required this.initialsStart,
    required this.initialsEnd,
    required this.initialsText,
    required this.focusRing,
    required this.errorRing,
    required this.loadingFill,
  });

  /// Default dark palette from the Relics spec.
  static const GyColors dark = GyColors(
    canvas: Color(0xFF0B0C0F),
    surface: Color(0xFF14161B),
    raised: Color(0xFF1C1F26),
    neutral: Color(0xFF23272F),
    hairline: Color.fromRGBO(255, 255, 255, 0.08),
    hairlineStrong: Color.fromRGBO(255, 255, 255, 0.14),
    text: Color(0xFFF4F5F7),
    textSecondary: Color(0xFF8E95A3),
    textFaint: Color(0xFF5C6370),
    accent: Color(0xFF8B7CFF),
    accentLight: Color(0xFFA79BFF),
    accentTint: Color.fromRGBO(139, 124, 255, 0.16),
    accentBorder: Color.fromRGBO(139, 124, 255, 0.45),
    accentSoft: Color.fromRGBO(139, 124, 255, 0.22),
    success: Color(0xFF4ADE80),
    warning: Color(0xFFF5B942),
    error: Color(0xFFF87171),
    onAccent: Color(0xFF0B0C0F),
    disabledFill: Color(0xFF1C1F26),
    disabledText: Color(0xFF5C6370),
    disabledIcon: Color(0xFF3E434D),
    chipDisabledText: Color(0xFF4A4F5A),
    avatarRing: Color(0xFF0E0F13),
    initialsStart: Color(0xFF2A2746),
    initialsEnd: Color(0xFF1C1F26),
    initialsText: Color(0xFFC9C2FF),
    focusRing: Color.fromRGBO(139, 124, 255, 0.22),
    errorRing: Color.fromRGBO(248, 113, 113, 0.16),
    loadingFill: Color.fromRGBO(139, 124, 255, 0.55),
  );

  final Color canvas;
  final Color surface;
  final Color raised;
  final Color neutral;
  final Color hairline;
  final Color hairlineStrong;
  final Color text;
  final Color textSecondary;
  final Color textFaint;
  final Color accent;
  final Color accentLight;
  final Color accentTint;
  final Color accentBorder;
  final Color accentSoft;
  final Color success;
  final Color warning;
  final Color error;
  final Color onAccent;
  final Color disabledFill;
  final Color disabledText;
  final Color disabledIcon;
  final Color chipDisabledText;
  final Color avatarRing;
  final Color initialsStart;
  final Color initialsEnd;
  final Color initialsText;
  final Color focusRing;
  final Color errorRing;
  final Color loadingFill;

  /// Resolves a [GyTone] to its solid color.
  Color tone(GyTone tone) {
    switch (tone) {
      case GyTone.accent:
        return accent;
      case GyTone.success:
        return success;
      case GyTone.warning:
        return warning;
      case GyTone.error:
        return error;
      case GyTone.neutral:
        return textSecondary;
    }
  }

  /// Tinted fill for a status label of [tone].
  Color toneFill(GyTone tone) {
    switch (tone) {
      case GyTone.accent:
        return accentTint;
      case GyTone.success:
        return success.withValues(alpha: 0.10);
      case GyTone.warning:
        return warning.withValues(alpha: 0.10);
      case GyTone.error:
        return error.withValues(alpha: 0.10);
      case GyTone.neutral:
        return const Color(0x00000000);
    }
  }

  /// Hairline border for a status label of [tone].
  Color toneBorder(GyTone tone) {
    switch (tone) {
      case GyTone.accent:
        return accentBorder;
      case GyTone.success:
        return success.withValues(alpha: 0.28);
      case GyTone.warning:
        return warning.withValues(alpha: 0.28);
      case GyTone.error:
        return error.withValues(alpha: 0.28);
      case GyTone.neutral:
        return hairlineStrong;
    }
  }

  /// Foreground for a status label of [tone].
  Color toneForeground(GyTone tone) {
    switch (tone) {
      case GyTone.accent:
        return accentLight;
      case GyTone.success:
        return success;
      case GyTone.warning:
        return warning;
      case GyTone.error:
        return error;
      case GyTone.neutral:
        return textSecondary;
    }
  }

  GyColors copyWith({
    Color? canvas,
    Color? surface,
    Color? raised,
    Color? neutral,
    Color? hairline,
    Color? hairlineStrong,
    Color? text,
    Color? textSecondary,
    Color? textFaint,
    Color? accent,
    Color? accentLight,
    Color? accentTint,
    Color? accentBorder,
    Color? accentSoft,
    Color? success,
    Color? warning,
    Color? error,
    Color? onAccent,
    Color? disabledFill,
    Color? disabledText,
    Color? disabledIcon,
    Color? chipDisabledText,
    Color? avatarRing,
    Color? initialsStart,
    Color? initialsEnd,
    Color? initialsText,
    Color? focusRing,
    Color? errorRing,
    Color? loadingFill,
  }) {
    return GyColors(
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      raised: raised ?? this.raised,
      neutral: neutral ?? this.neutral,
      hairline: hairline ?? this.hairline,
      hairlineStrong: hairlineStrong ?? this.hairlineStrong,
      text: text ?? this.text,
      textSecondary: textSecondary ?? this.textSecondary,
      textFaint: textFaint ?? this.textFaint,
      accent: accent ?? this.accent,
      accentLight: accentLight ?? this.accentLight,
      accentTint: accentTint ?? this.accentTint,
      accentBorder: accentBorder ?? this.accentBorder,
      accentSoft: accentSoft ?? this.accentSoft,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      error: error ?? this.error,
      onAccent: onAccent ?? this.onAccent,
      disabledFill: disabledFill ?? this.disabledFill,
      disabledText: disabledText ?? this.disabledText,
      disabledIcon: disabledIcon ?? this.disabledIcon,
      chipDisabledText: chipDisabledText ?? this.chipDisabledText,
      avatarRing: avatarRing ?? this.avatarRing,
      initialsStart: initialsStart ?? this.initialsStart,
      initialsEnd: initialsEnd ?? this.initialsEnd,
      initialsText: initialsText ?? this.initialsText,
      focusRing: focusRing ?? this.focusRing,
      errorRing: errorRing ?? this.errorRing,
      loadingFill: loadingFill ?? this.loadingFill,
    );
  }
}
