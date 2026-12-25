import 'package:flutter/widgets.dart';

import 'gy_portal_kind.dart';
import 'gy_portal_transition.dart';

/// Liquid ripple portal transition.
class GyLiquidRippleTransition extends StatelessWidget {
  const GyLiquidRippleTransition({
    super.key,
    required this.animation,
    required this.child,
    this.outgoing,
    this.origin,
    this.color,
    this.curve,
    this.captureRouteBackground = false,
  });

  /// Drive from 0 to 1.
  final Animation<double> animation;

  /// Incoming view.
  final Widget child;

  /// Optional outgoing view.
  final Widget? outgoing;

  /// Ripple origin as [Alignment], [Offset], [Rect], or [GyPortalOrigin].
  final Object? origin;

  /// Crest highlight. Defaults to the theme accent.
  final Color? color;

  /// Optional progress curve.
  final Curve? curve;

  /// Snapshot the route underneath when used by [GyPortalRoute].
  final bool captureRouteBackground;

  @override
  Widget build(BuildContext context) {
    return GyPortalTransition(
      kind: GyPortalKind.liquidRipple,
      animation: animation,
      outgoing: outgoing,
      origin: origin,
      color: color,
      curve: curve,
      captureRouteBackground: captureRouteBackground,
      child: child,
    );
  }
}

/// Circular ink reveal portal transition.
class GyCircularInkTransition extends StatelessWidget {
  const GyCircularInkTransition({
    super.key,
    required this.animation,
    required this.child,
    this.outgoing,
    this.origin,
    this.color,
    this.curve,
    this.captureRouteBackground = false,
  });

  /// Drive from 0 to 1.
  final Animation<double> animation;

  /// Incoming view.
  final Widget child;

  /// Optional outgoing view.
  final Widget? outgoing;

  /// Ink origin as [Alignment], [Offset], [Rect], or [GyPortalOrigin].
  final Object? origin;

  /// Ink tint. Defaults to the theme accent.
  final Color? color;

  /// Optional progress curve.
  final Curve? curve;

  /// Snapshot the route underneath when used by [GyPortalRoute].
  final bool captureRouteBackground;

  @override
  Widget build(BuildContext context) {
    return GyPortalTransition(
      kind: GyPortalKind.circularInk,
      animation: animation,
      outgoing: outgoing,
      origin: origin,
      color: color,
      curve: curve,
      captureRouteBackground: captureRouteBackground,
      child: child,
    );
  }
}

/// Burn / dissolve portal transition.
class GyBurnDissolveTransition extends StatelessWidget {
  const GyBurnDissolveTransition({
    super.key,
    required this.animation,
    required this.child,
    this.outgoing,
    this.origin,
    this.color,
    this.curve,
    this.captureRouteBackground = false,
  });

  /// Drive from 0 to 1.
  final Animation<double> animation;

  /// Incoming view.
  final Widget child;

  /// Optional outgoing view.
  final Widget? outgoing;

  /// Noise seed origin.
  final Object? origin;

  /// Ember colour. Defaults to the theme accent.
  final Color? color;

  /// Optional progress curve.
  final Curve? curve;

  /// Snapshot the route underneath when used by [GyPortalRoute].
  final bool captureRouteBackground;

  @override
  Widget build(BuildContext context) {
    return GyPortalTransition(
      kind: GyPortalKind.burnDissolve,
      animation: animation,
      outgoing: outgoing,
      origin: origin,
      color: color,
      curve: curve,
      captureRouteBackground: captureRouteBackground,
      child: child,
    );
  }
}

/// Pixelate morph portal transition.
class GyPixelateMorphTransition extends StatelessWidget {
  const GyPixelateMorphTransition({
    super.key,
    required this.animation,
    required this.child,
    this.outgoing,
    this.curve,
    this.captureRouteBackground = false,
  });

  /// Drive from 0 to 1.
  final Animation<double> animation;

  /// Incoming view.
  final Widget child;

  /// Optional outgoing view.
  final Widget? outgoing;

  /// Optional progress curve.
  final Curve? curve;

  /// Snapshot the route underneath when used by [GyPortalRoute].
  final bool captureRouteBackground;

  @override
  Widget build(BuildContext context) {
    return GyPortalTransition(
      kind: GyPortalKind.pixelateMorph,
      animation: animation,
      outgoing: outgoing,
      curve: curve,
      captureRouteBackground: captureRouteBackground,
      child: child,
    );
  }
}

/// Genie portal transition.
class GyGenieTransition extends StatelessWidget {
  const GyGenieTransition({
    super.key,
    required this.animation,
    required this.child,
    this.outgoing,
    this.origin,
    this.radius,
    this.curve,
    this.captureRouteBackground = false,
  });

  /// Drive from 0 to 1.
  final Animation<double> animation;

  /// Incoming view.
  final Widget child;

  /// Optional outgoing view.
  final Widget? outgoing;

  /// Target icon or button rect.
  final Object? origin;

  /// Target squircle radius.
  final double? radius;

  /// Optional progress curve.
  final Curve? curve;

  /// Snapshot the route underneath when used by [GyPortalRoute].
  final bool captureRouteBackground;

  @override
  Widget build(BuildContext context) {
    return GyPortalTransition(
      kind: GyPortalKind.genie,
      animation: animation,
      outgoing: outgoing,
      origin: origin,
      radius: radius,
      curve: curve,
      captureRouteBackground: captureRouteBackground,
      child: child,
    );
  }
}

/// Liquid metaball portal transition.
class GyLiquidMetaballTransition extends StatelessWidget {
  const GyLiquidMetaballTransition({
    super.key,
    required this.animation,
    required this.child,
    this.outgoing,
    this.origin,
    this.color,
    this.radius,
    this.curve,
    this.captureRouteBackground = false,
  });

  /// Drive from 0 to 1.
  final Animation<double> animation;

  /// Incoming view.
  final Widget child;

  /// Optional outgoing view.
  final Widget? outgoing;

  /// Source pill or button rect.
  final Object? origin;

  /// Goo tint. Defaults to the theme accent.
  final Color? color;

  /// Destination squircle radius.
  final double? radius;

  /// Optional progress curve.
  final Curve? curve;

  /// Snapshot the route underneath when used by [GyPortalRoute].
  final bool captureRouteBackground;

  @override
  Widget build(BuildContext context) {
    return GyPortalTransition(
      kind: GyPortalKind.liquidMetaball,
      animation: animation,
      outgoing: outgoing,
      origin: origin,
      color: color,
      radius: radius,
      curve: curve,
      captureRouteBackground: captureRouteBackground,
      child: child,
    );
  }
}

/// Page curl portal transition.
class GyPageCurlTransition extends StatelessWidget {
  const GyPageCurlTransition({
    super.key,
    required this.animation,
    required this.child,
    this.outgoing,
    this.direction = const Offset(-1, 0),
    this.curve,
    this.captureRouteBackground = false,
  });

  /// Drive from 0 to 1.
  final Animation<double> animation;

  /// Incoming view.
  final Widget child;

  /// Optional outgoing view.
  final Widget? outgoing;

  /// Curl direction. Defaults to peeling from the right edge.
  final Offset direction;

  /// Optional progress curve.
  final Curve? curve;

  /// Snapshot the route underneath when used by [GyPortalRoute].
  final bool captureRouteBackground;

  @override
  Widget build(BuildContext context) {
    return GyPortalTransition(
      kind: GyPortalKind.pageCurl,
      animation: animation,
      outgoing: outgoing,
      direction: direction,
      curve: curve,
      captureRouteBackground: captureRouteBackground,
      child: child,
    );
  }
}

/// Particle disintegration portal transition.
class GyParticleDisintegrationTransition extends StatelessWidget {
  const GyParticleDisintegrationTransition({
    super.key,
    required this.animation,
    required this.child,
    this.outgoing,
    this.origin,
    this.color,
    this.curve,
    this.captureRouteBackground = false,
  });

  /// Drive from 0 to 1.
  final Animation<double> animation;

  /// Incoming view.
  final Widget child;

  /// Optional outgoing view.
  final Widget? outgoing;

  /// Drift origin.
  final Object? origin;

  /// Spark colour. Defaults to the theme accent.
  final Color? color;

  /// Optional progress curve.
  final Curve? curve;

  /// Snapshot the route underneath when used by [GyPortalRoute].
  final bool captureRouteBackground;

  @override
  Widget build(BuildContext context) {
    return GyPortalTransition(
      kind: GyPortalKind.particleDisintegration,
      animation: animation,
      outgoing: outgoing,
      origin: origin,
      color: color,
      curve: curve,
      captureRouteBackground: captureRouteBackground,
      child: child,
    );
  }
}

/// Glass lens sweep portal transition.
class GyGlassLensSweepTransition extends StatelessWidget {
  const GyGlassLensSweepTransition({
    super.key,
    required this.animation,
    required this.child,
    this.outgoing,
    this.color,
    this.direction = const Offset(1, 0),
    this.curve,
    this.captureRouteBackground = false,
  });

  /// Drive from 0 to 1.
  final Animation<double> animation;

  /// Incoming view.
  final Widget child;

  /// Optional outgoing view.
  final Widget? outgoing;

  /// Glass tint. Defaults to the theme accent.
  final Color? color;

  /// Sweep direction.
  final Offset direction;

  /// Optional progress curve.
  final Curve? curve;

  /// Snapshot the route underneath when used by [GyPortalRoute].
  final bool captureRouteBackground;

  @override
  Widget build(BuildContext context) {
    return GyPortalTransition(
      kind: GyPortalKind.glassLensSweep,
      animation: animation,
      outgoing: outgoing,
      color: color,
      direction: direction,
      curve: curve,
      captureRouteBackground: captureRouteBackground,
      child: child,
    );
  }
}

/// Shared-element hero portal transition with background blur.
class GySharedHeroBlurTransition extends StatelessWidget {
  const GySharedHeroBlurTransition({
    super.key,
    required this.animation,
    required this.child,
    this.outgoing,
    this.origin,
    this.color,
    this.radius,
    this.curve,
    this.captureRouteBackground = false,
  });

  /// Drive from 0 to 1.
  final Animation<double> animation;

  /// Incoming detail page.
  final Widget child;

  /// Optional outgoing view.
  final Widget? outgoing;

  /// Source squircle card rect.
  final Object? origin;

  /// Accent rim. Defaults to the theme accent.
  final Color? color;

  /// Source squircle radius.
  final double? radius;

  /// Optional progress curve.
  final Curve? curve;

  /// Snapshot the route underneath when used by [GyPortalRoute].
  final bool captureRouteBackground;

  @override
  Widget build(BuildContext context) {
    return GyPortalTransition(
      kind: GyPortalKind.sharedHeroBlur,
      animation: animation,
      outgoing: outgoing,
      origin: origin,
      color: color,
      radius: radius,
      curve: curve,
      captureRouteBackground: captureRouteBackground,
      child: child,
    );
  }
}
