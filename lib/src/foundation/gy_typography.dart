import 'package:flutter/painting.dart';

import 'gy_colors.dart';

/// Type scale for Graveyard UI.
///
/// Relics ships with the platform UI font so the package stays free of
/// third-party runtime dependencies. Sizes, weights, and tracking follow the
/// visual spec.
class GyTypography {
  const GyTypography({required this.colors, this.fontFamily});

  factory GyTypography.dark({String? fontFamily}) {
    return GyTypography(colors: GyColors.dark, fontFamily: fontFamily);
  }

  final GyColors colors;
  final String? fontFamily;

  TextStyle get display => TextStyle(
        fontFamily: fontFamily,
        fontSize: 32,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.64,
        height: 1.15,
        color: colors.text,
      );

  TextStyle get title => TextStyle(
        fontFamily: fontFamily,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.18,
        height: 1.25,
        color: colors.text,
      );

  TextStyle get titleSmall => TextStyle(
        fontFamily: fontFamily,
        fontSize: 15,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.08,
        height: 1.25,
        color: colors.text,
      );

  TextStyle get body => TextStyle(
        fontFamily: fontFamily,
        fontSize: 14.5,
        fontWeight: FontWeight.w500,
        letterSpacing: -0.07,
        height: 1.35,
        color: colors.text,
      );

  TextStyle get bodySmall => TextStyle(
        fontFamily: fontFamily,
        fontSize: 13.5,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: colors.textSecondary,
      );

  TextStyle get label => TextStyle(
        fontFamily: fontFamily,
        fontSize: 13,
        fontWeight: FontWeight.w500,
        height: 1.2,
        color: colors.textSecondary,
      );

  TextStyle get helper => TextStyle(
        fontFamily: fontFamily,
        fontSize: 12.5,
        fontWeight: FontWeight.w400,
        height: 1.3,
        color: colors.textSecondary,
      );

  TextStyle get caption => TextStyle(
        fontFamily: fontFamily,
        fontSize: 12,
        fontWeight: FontWeight.w600,
        height: 1.2,
        color: colors.text,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  TextStyle get overline => TextStyle(
        fontFamily: fontFamily,
        fontSize: 11.5,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.92,
        height: 1.2,
        color: colors.textSecondary,
      );

  TextStyle button(double size) => TextStyle(
        fontFamily: fontFamily,
        fontSize: size,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.07,
        height: 1.1,
      );

  GyTypography copyWith({GyColors? colors, String? fontFamily}) {
    return GyTypography(
      colors: colors ?? this.colors,
      fontFamily: fontFamily ?? this.fontFamily,
    );
  }
}
