import 'package:flutter/widgets.dart';

import 'gy_theme_data.dart';

/// Provides [GyThemeData] to Relics descendants.
class GyTheme extends InheritedWidget {
  const GyTheme({
    super.key,
    required this.data,
    required super.child,
  });

  final GyThemeData data;

  /// Returns the nearest [GyThemeData], or the dark Relics theme if none is
  /// in the tree.
  static GyThemeData of(BuildContext context) {
    final theme = context.dependOnInheritedWidgetOfExactType<GyTheme>();
    return theme?.data ?? GyThemeData.dark();
  }

  /// Looks up [GyThemeData] without registering a dependency.
  static GyThemeData? maybeOf(BuildContext context) {
    return context.getInheritedWidgetOfExactType<GyTheme>()?.data;
  }

  @override
  bool updateShouldNotify(GyTheme oldWidget) => data != oldWidget.data;
}
