import 'package:flutter/animation.dart';

import '../foundation/gy_springs.dart';

/// The ten Graveyard portal transitions.
enum GyPortalKind {
  /// Water ripple that refracts the wave crest from a tap origin.
  liquidRipple,

  /// Growing circle with a wobbly organic ink edge.
  circularInk,

  /// Procedural burn with a glowing ember edge.
  burnDissolve,

  /// Quantize to chunky pixels, swap, then sharpen.
  pixelateMorph,

  /// macOS-style genie squeeze into a target rect.
  genie,

  /// Gooey metaball morph from a pill into a squircle.
  liquidMetaball,

  /// Paper curl with shading, highlight, and cast shadow.
  pageCurl,

  /// Screen fractures into drifting dust.
  particleDisintegration,

  /// Frosted chromatic glass band that sweeps and swaps.
  glassLensSweep,

  /// Squircle card grows into the detail page while the background blurs.
  sharedHeroBlur,
}

/// Default timing, spring, and origin behaviour for each [GyPortalKind].
class GyPortalDefaults {
  const GyPortalDefaults._();

  /// Default portal duration. Long enough for shader motion to read clearly.
  static const Duration duration = Duration(milliseconds: 720);

  /// Spring used when a portal does not override [curve].
  static SpringDescription springFor(GyPortalKind kind) {
    switch (kind) {
      case GyPortalKind.liquidRipple:
      case GyPortalKind.circularInk:
      case GyPortalKind.liquidMetaball:
      case GyPortalKind.sharedHeroBlur:
        return GySprings.gentle;
      case GyPortalKind.genie:
      case GyPortalKind.pageCurl:
        return GySprings.snappy;
      case GyPortalKind.burnDissolve:
      case GyPortalKind.pixelateMorph:
      case GyPortalKind.particleDisintegration:
      case GyPortalKind.glassLensSweep:
        return GySprings.stiff;
    }
  }

  /// Duration-based spring curve for [kind].
  static Curve curveFor(GyPortalKind kind, {Duration duration = duration}) {
    return GySpringCurve(spring: springFor(kind), duration: duration);
  }

  /// Whether [kind] is anchored to a point or rect origin.
  static bool usesOrigin(GyPortalKind kind) {
    switch (kind) {
      case GyPortalKind.liquidRipple:
      case GyPortalKind.circularInk:
      case GyPortalKind.burnDissolve:
      case GyPortalKind.genie:
      case GyPortalKind.liquidMetaball:
      case GyPortalKind.particleDisintegration:
      case GyPortalKind.sharedHeroBlur:
        return true;
      case GyPortalKind.pixelateMorph:
      case GyPortalKind.pageCurl:
      case GyPortalKind.glassLensSweep:
        return false;
    }
  }
}
