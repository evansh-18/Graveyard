import 'package:material_ui/material_ui.dart';

import 'gy_portal_kind.dart';
import 'gy_portal_transition.dart';

/// Drop-in [PageRoute] with Graveyard portal transitions.
///
/// Named constructors cover all ten portals. [origin] accepts [Alignment],
/// [Offset], [Rect], or [GyPortalOrigin]. When
/// [MediaQuery.disableAnimationsOf] is true, the route cross-fades.
class GyPortalRoute<T> extends PageRoute<T> {
  /// Creates a portal route for [kind].
  GyPortalRoute({
    required this.kind,
    required this.builder,
    this.origin,
    this.color,
    this.radius,
    this.curve,
    this.direction = const Offset(-1, 0),
    Duration? duration,
    Duration? reverseDuration,
    super.settings,
    super.fullscreenDialog,
    super.requestFocus,
    super.allowSnapshotting = false,
  })  : _duration = duration ?? GyPortalDefaults.duration,
        _reverseDuration =
            reverseDuration ?? duration ?? GyPortalDefaults.duration;

  /// Liquid ripple from [origin].
  factory GyPortalRoute.liquidRipple({
    required WidgetBuilder builder,
    Object? origin,
    Color? color,
    Curve? curve,
    Duration? duration,
    Duration? reverseDuration,
    RouteSettings? settings,
    bool fullscreenDialog = false,
  }) {
    return GyPortalRoute<T>(
      kind: GyPortalKind.liquidRipple,
      builder: builder,
      origin: origin,
      color: color,
      curve: curve,
      duration: duration,
      reverseDuration: reverseDuration,
      settings: settings,
      fullscreenDialog: fullscreenDialog,
    );
  }

  /// Circular ink reveal from [origin].
  factory GyPortalRoute.circularInk({
    required WidgetBuilder builder,
    Object? origin,
    Color? color,
    Curve? curve,
    Duration? duration,
    Duration? reverseDuration,
    RouteSettings? settings,
    bool fullscreenDialog = false,
  }) {
    return GyPortalRoute<T>(
      kind: GyPortalKind.circularInk,
      builder: builder,
      origin: origin,
      color: color,
      curve: curve,
      duration: duration,
      reverseDuration: reverseDuration,
      settings: settings,
      fullscreenDialog: fullscreenDialog,
    );
  }

  /// Burn / dissolve with an ember edge.
  factory GyPortalRoute.burnDissolve({
    required WidgetBuilder builder,
    Object? origin,
    Color? color,
    Curve? curve,
    Duration? duration,
    Duration? reverseDuration,
    RouteSettings? settings,
    bool fullscreenDialog = false,
  }) {
    return GyPortalRoute<T>(
      kind: GyPortalKind.burnDissolve,
      builder: builder,
      origin: origin,
      color: color,
      curve: curve,
      duration: duration,
      reverseDuration: reverseDuration,
      settings: settings,
      fullscreenDialog: fullscreenDialog,
    );
  }

  /// Pixelate morph.
  factory GyPortalRoute.pixelateMorph({
    required WidgetBuilder builder,
    Curve? curve,
    Duration? duration,
    Duration? reverseDuration,
    RouteSettings? settings,
    bool fullscreenDialog = false,
  }) {
    return GyPortalRoute<T>(
      kind: GyPortalKind.pixelateMorph,
      builder: builder,
      curve: curve,
      duration: duration,
      reverseDuration: reverseDuration,
      settings: settings,
      fullscreenDialog: fullscreenDialog,
    );
  }

  /// Genie squeeze into [origin].
  factory GyPortalRoute.genie({
    required WidgetBuilder builder,
    Object? origin,
    double? radius,
    Curve? curve,
    Duration? duration,
    Duration? reverseDuration,
    RouteSettings? settings,
    bool fullscreenDialog = false,
  }) {
    return GyPortalRoute<T>(
      kind: GyPortalKind.genie,
      builder: builder,
      origin: origin,
      radius: radius,
      curve: curve,
      duration: duration,
      reverseDuration: reverseDuration,
      settings: settings,
      fullscreenDialog: fullscreenDialog,
    );
  }

  /// Liquid metaball morph from [origin].
  factory GyPortalRoute.liquidMetaball({
    required WidgetBuilder builder,
    Object? origin,
    Color? color,
    double? radius,
    Curve? curve,
    Duration? duration,
    Duration? reverseDuration,
    RouteSettings? settings,
    bool fullscreenDialog = false,
  }) {
    return GyPortalRoute<T>(
      kind: GyPortalKind.liquidMetaball,
      builder: builder,
      origin: origin,
      color: color,
      radius: radius,
      curve: curve,
      duration: duration,
      reverseDuration: reverseDuration,
      settings: settings,
      fullscreenDialog: fullscreenDialog,
    );
  }

  /// Page curl.
  factory GyPortalRoute.pageCurl({
    required WidgetBuilder builder,
    Offset direction = const Offset(-1, 0),
    Curve? curve,
    Duration? duration,
    Duration? reverseDuration,
    RouteSettings? settings,
    bool fullscreenDialog = false,
  }) {
    return GyPortalRoute<T>(
      kind: GyPortalKind.pageCurl,
      builder: builder,
      direction: direction,
      curve: curve,
      duration: duration,
      reverseDuration: reverseDuration,
      settings: settings,
      fullscreenDialog: fullscreenDialog,
    );
  }

  /// Particle disintegration.
  factory GyPortalRoute.particleDisintegration({
    required WidgetBuilder builder,
    Object? origin,
    Color? color,
    Curve? curve,
    Duration? duration,
    Duration? reverseDuration,
    RouteSettings? settings,
    bool fullscreenDialog = false,
  }) {
    return GyPortalRoute<T>(
      kind: GyPortalKind.particleDisintegration,
      builder: builder,
      origin: origin,
      color: color,
      curve: curve,
      duration: duration,
      reverseDuration: reverseDuration,
      settings: settings,
      fullscreenDialog: fullscreenDialog,
    );
  }

  /// Glass lens sweep.
  factory GyPortalRoute.glassLensSweep({
    required WidgetBuilder builder,
    Color? color,
    Offset direction = const Offset(1, 0),
    Curve? curve,
    Duration? duration,
    Duration? reverseDuration,
    RouteSettings? settings,
    bool fullscreenDialog = false,
  }) {
    return GyPortalRoute<T>(
      kind: GyPortalKind.glassLensSweep,
      builder: builder,
      color: color,
      direction: direction,
      curve: curve,
      duration: duration,
      reverseDuration: reverseDuration,
      settings: settings,
      fullscreenDialog: fullscreenDialog,
    );
  }

  /// Shared squircle hero with background blur.
  factory GyPortalRoute.sharedHeroBlur({
    required WidgetBuilder builder,
    Object? origin,
    Color? color,
    double? radius,
    Curve? curve,
    Duration? duration,
    Duration? reverseDuration,
    RouteSettings? settings,
    bool fullscreenDialog = false,
  }) {
    return GyPortalRoute<T>(
      kind: GyPortalKind.sharedHeroBlur,
      builder: builder,
      origin: origin,
      color: color,
      radius: radius,
      curve: curve,
      duration: duration,
      reverseDuration: reverseDuration,
      settings: settings,
      fullscreenDialog: fullscreenDialog,
    );
  }

  /// Transition family.
  final GyPortalKind kind;

  /// Builds the destination page.
  final WidgetBuilder builder;

  /// Origin as [Alignment], [Offset], [Rect], or [GyPortalOrigin].
  final Object? origin;

  /// Accent colour for ember, ink, and glass edges.
  final Color? color;

  /// Squircle radius for hero and metaball morphs.
  final double? radius;

  /// Progress curve. Defaults to the kind's Graveyard spring curve.
  final Curve? curve;

  /// Sweep / curl direction.
  final Offset direction;

  final Duration _duration;
  final Duration _reverseDuration;

  @override
  Duration get transitionDuration => _duration;

  @override
  Duration get reverseTransitionDuration => _reverseDuration;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  bool get maintainState => true;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    return builder(context);
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final resolvedCurve = curve ??
        GyPortalDefaults.curveFor(kind, duration: transitionDuration);
    return GyPortalTransition(
      kind: kind,
      animation: animation,
      origin: origin,
      color: color,
      radius: radius,
      curve: resolvedCurve,
      direction: direction,
      captureRouteBackground: true,
      child: child,
    );
  }
}
