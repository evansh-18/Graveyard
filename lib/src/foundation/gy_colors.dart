import 'package:flutter/painting.dart';

/// Semantic status tones used by badges, avatars, chips, and list tiles.
enum GyTone { accent, success, warning, error, neutral }

/// Dark-first color tokens for Graveyard UI.
///
/// The default palette pairs a Crimson canvas with Oxblood surfaces, type,
/// and accent. The red scale is used for hover, charts, and readable accent
/// marks on dark fills.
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
    required this.accentHover,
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

  /// Red scale for hover states, charts, and sequential emphasis.
  static const Color red50 = Color(0xFFFDECEC);
  static const Color red100 = Color(0xFFF9CFCF);
  static const Color red200 = Color(0xFFF2A3A3);
  static const Color red300 = Color(0xFFEA7275);
  static const Color red400 = Color(0xFFE0474F);
  static const Color red500 = Color(0xFFD7263D);
  static const Color red600 = Color(0xFFB51D33);
  static const Color red700 = Color(0xFF8F182A);
  static const Color red800 = Color(0xFF691421);
  static const Color red900 = Color(0xFF430E17);

  /// Ordered red scale from 50 through 900.
  static const List<Color> redScale = [
    red50,
    red100,
    red200,
    red300,
    red400,
    red500,
    red600,
    red700,
    red800,
    red900,
  ];

  /// Default dark palette: Crimson canvas, Oxblood surfaces and accent.
  static const GyColors dark = GyColors(
    canvas: Color(0xFF0A0A0A),
    surface: Color(0xFF191111),
    raised: Color(0xFF221718),
    neutral: Color(0xFF2F2122),
    hairline: Color(0xFF2F2122),
    hairlineStrong: Color(0xFF3F2E2F),
    text: Color(0xFFEDE3E1),
    textSecondary: Color(0xFFA18F8D),
    textFaint: Color(0xFF6E605E),
    accent: Color(0xFF9B2226),
    accentHover: red500,
    accentLight: red300,
    accentTint: Color.fromRGBO(155, 34, 38, 0.16),
    accentBorder: red700,
    accentSoft: Color.fromRGBO(224, 71, 79, 0.22),
    success: Color(0xFF4ADE80),
    warning: Color(0xFFF5B942),
    error: Color(0xFFE0685C),
    onAccent: Color(0xFFFFFFFF),
    disabledFill: Color(0xFF221718),
    disabledText: Color(0xFF6E605E),
    disabledIcon: Color(0xFF4A3C3B),
    chipDisabledText: Color(0xFF5A4C4A),
    avatarRing: Color(0xFF0A0A0A),
    initialsStart: red900,
    initialsEnd: Color(0xFF221718),
    initialsText: red200,
    focusRing: Color.fromRGBO(234, 114, 117, 0.22),
    errorRing: Color.fromRGBO(224, 104, 92, 0.16),
    loadingFill: Color.fromRGBO(155, 34, 38, 0.55),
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
  final Color accentHover;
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
    Color? accentHover,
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
      accentHover: accentHover ?? this.accentHover,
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
