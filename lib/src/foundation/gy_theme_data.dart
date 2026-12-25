import 'package:material_ui/material_ui.dart';

import 'gy_colors.dart';
import 'gy_motion.dart';
import 'gy_typography.dart';

/// Immutable theme configuration for Graveyard UI.
class GyThemeData {
  const GyThemeData({
    required this.colors,
    required this.typography,
    this.brightness = Brightness.dark,
  });

  /// Dark-first Relics theme.
  factory GyThemeData.dark({String? fontFamily}) {
    const colors = GyColors.dark;
    return GyThemeData(
      colors: colors,
      typography: GyTypography(colors: colors, fontFamily: fontFamily),
    );
  }

  final GyColors colors;
  final GyTypography typography;
  final Brightness brightness;

  /// Material [ThemeData] aligned with Graveyard tokens so host apps can drop
  /// Relics into a [MaterialApp] without fighting default colors.
  ThemeData toThemeData() {
    final base = brightness == Brightness.dark
        ? ThemeData.dark(useMaterial3: true)
        : ThemeData.light(useMaterial3: true);
    return base.copyWith(
      brightness: brightness,
      scaffoldBackgroundColor: colors.canvas,
      canvasColor: colors.canvas,
      cardColor: colors.surface,
      dividerColor: colors.hairlineStrong,
      splashColor: colors.accentLight.withValues(alpha: 0.12),
      highlightColor: colors.accentLight.withValues(alpha: 0.08),
      hoverColor: colors.accentHover.withValues(alpha: 0.10),
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: colors.accent,
        onPrimary: colors.onAccent,
        secondary: colors.accentLight,
        onSecondary: colors.onAccent,
        error: colors.error,
        onError: colors.onAccent,
        outline: colors.hairlineStrong,
        surface: colors.surface,
        onSurface: colors.text,
      ),
      textTheme: TextTheme(
        displaySmall: typography.display,
        titleLarge: typography.title,
        titleMedium: typography.titleSmall,
        bodyLarge: typography.body,
        bodyMedium: typography.bodySmall,
        labelLarge: typography.button(14.5),
        labelMedium: typography.label,
        labelSmall: typography.overline,
      ),
      iconTheme: IconThemeData(color: colors.text, size: 19),
      dividerTheme: DividerThemeData(
        color: colors.hairlineStrong,
        thickness: 1,
        space: 1,
      ),
    );
  }

  GyThemeData copyWith({
    GyColors? colors,
    GyTypography? typography,
    Brightness? brightness,
  }) {
    final nextColors = colors ?? this.colors;
    return GyThemeData(
      colors: nextColors,
      typography: typography ?? this.typography.copyWith(colors: nextColors),
      brightness: brightness ?? this.brightness,
    );
  }
}

/// Convenience access to motion tokens from theme-aware widgets.
GyMotionTokens get gyMotion => const GyMotionTokens();

/// Instance wrapper so motion can later become themeable.
class GyMotionTokens {
  const GyMotionTokens();

  Duration get fast => GyMotion.fast;
  Duration get normal => GyMotion.normal;
  Duration get slow => GyMotion.slow;
  Curve get standard => GyMotion.standard;
}
