#version 460 core
// Graveyard Portals — particle disintegration into drifting dust.
#include <flutter/runtime_effect.glsl>
precision highp float;

uniform sampler2D uFrom;
uniform sampler2D uTo;
uniform vec2 uSize;
uniform float uProgress;
uniform vec2 uOrigin;
uniform vec4 uOriginRect;
uniform vec4 uColor;
uniform float uRadius;
uniform vec2 uDirection;

out vec4 fragColor;

float hash(vec2 p) {
  return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

void main() {
  vec2 frag = FlutterFragCoord().xy;
  vec2 uv = frag / max(uSize, vec2(1.0));
  float t = clamp(uProgress, 0.0, 1.0);
  vec4 toC = texture(uTo, clamp(uv, vec2(0.001), vec2(0.999)));
  vec4 fromC = texture(uFrom, clamp(uv, vec2(0.001), vec2(0.999)));

  float cell = 7.0;
  vec2 grid = floor(frag / cell);
  float rnd = hash(grid);
  float rnd2 = hash(grid + 19.7);
  float delay = rnd * 0.45;
  float localT = clamp((t - delay) / max(1.0 - delay, 0.001), 0.0, 1.0);

  vec2 originUv = uOrigin / max(uSize, vec2(1.0));
  vec2 drift = vec2(rnd - 0.5, rnd2 - 0.35) * localT * 0.28;
  drift += (uv - originUv) * localT * 0.08;
  drift.y -= localT * localT * 0.12;
  vec2 srcUv = uv - drift;
  vec4 dust = texture(uFrom, clamp(srcUv, vec2(0.001), vec2(0.999)));

  float alive = 1.0 - smoothstep(0.15, 1.0, localT);
  float spark = step(0.82, rnd2) * (1.0 - localT) * t;
  vec4 mixed = mix(toC, dust, alive);
  mixed.rgb += uColor.rgb * spark * 0.55 * mixed.a;
  mixed.a = mix(toC.a, max(dust.a, toC.a), alive);
  if (t <= 0.001) {
    mixed = fromC;
  }
  if (t >= 0.999) {
    mixed = toC;
  }
  fragColor = mixed;
}
