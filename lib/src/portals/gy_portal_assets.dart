import 'dart:ui' as ui;

import 'gy_portal_kind.dart';

/// Cached fragment programs for Graveyard portal shaders.
class GyPortalAssets {
  GyPortalAssets._();

  static final Map<GyPortalKind, ui.FragmentProgram> _programs =
      <GyPortalKind, ui.FragmentProgram>{};
  static Future<void>? _loading;
  static bool shadersAvailable = false;

  static const Map<GyPortalKind, String> _packaged = <GyPortalKind, String>{
    GyPortalKind.liquidRipple:
        'packages/graveyard/shaders/portal_liquid_ripple.frag',
    GyPortalKind.circularInk:
        'packages/graveyard/shaders/portal_circular_ink.frag',
    GyPortalKind.burnDissolve:
        'packages/graveyard/shaders/portal_burn_dissolve.frag',
    GyPortalKind.pixelateMorph:
        'packages/graveyard/shaders/portal_pixelate_morph.frag',
    GyPortalKind.genie: 'packages/graveyard/shaders/portal_genie.frag',
    GyPortalKind.liquidMetaball:
        'packages/graveyard/shaders/portal_liquid_metaball.frag',
    GyPortalKind.pageCurl: 'packages/graveyard/shaders/portal_page_curl.frag',
    GyPortalKind.particleDisintegration:
        'packages/graveyard/shaders/portal_particle_disintegration.frag',
    GyPortalKind.glassLensSweep:
        'packages/graveyard/shaders/portal_glass_lens_sweep.frag',
    GyPortalKind.sharedHeroBlur:
        'packages/graveyard/shaders/portal_shared_hero_blur.frag',
  };

  static const Map<GyPortalKind, String> _local = <GyPortalKind, String>{
    GyPortalKind.liquidRipple: 'shaders/portal_liquid_ripple.frag',
    GyPortalKind.circularInk: 'shaders/portal_circular_ink.frag',
    GyPortalKind.burnDissolve: 'shaders/portal_burn_dissolve.frag',
    GyPortalKind.pixelateMorph: 'shaders/portal_pixelate_morph.frag',
    GyPortalKind.genie: 'shaders/portal_genie.frag',
    GyPortalKind.liquidMetaball: 'shaders/portal_liquid_metaball.frag',
    GyPortalKind.pageCurl: 'shaders/portal_page_curl.frag',
    GyPortalKind.particleDisintegration:
        'shaders/portal_particle_disintegration.frag',
    GyPortalKind.glassLensSweep: 'shaders/portal_glass_lens_sweep.frag',
    GyPortalKind.sharedHeroBlur: 'shaders/portal_shared_hero_blur.frag',
  };

  /// Loads every portal shader. Safe to call more than once.
  static Future<void> load() {
    if (_programs.length == GyPortalKind.values.length) {
      return Future<void>.value();
    }
    return _loading ??= _load().whenComplete(() {
      if (_programs.length != GyPortalKind.values.length) {
        _loading = null;
      }
    });
  }

  /// Program for [kind], or null when shaders are unavailable.
  static ui.FragmentProgram? program(GyPortalKind kind) => _programs[kind];

  static Future<void> _load() async {
    var loaded = 0;
    for (final kind in GyPortalKind.values) {
      try {
        _programs[kind] = await _loadShader(_packaged[kind]!, _local[kind]!);
        loaded += 1;
      } catch (_) {
        _programs.remove(kind);
      }
    }
    shadersAvailable = loaded == GyPortalKind.values.length;
  }

  static Future<ui.FragmentProgram> _loadShader(
    String packaged,
    String local,
  ) async {
    try {
      return await ui.FragmentProgram.fromAsset(packaged);
    } catch (_) {
      return ui.FragmentProgram.fromAsset(local);
    }
  }
}

/// Loads portal shaders. Call before the first transition when possible.
Future<void> gyPrecachePortals() => GyPortalAssets.load();
