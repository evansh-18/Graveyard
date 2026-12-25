#version 460 core
// Graveyard Portals — refracting frosted glass lens sweep.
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

vec4 frostFrom(vec2 uv, vec2 texel) {
  vec4 c = texture(uFrom, clamp(uv, vec2(0.001), vec2(0.999))) * 0.28;
  c += texture(uFrom, clamp(uv + vec2(texel.x, 0.0), vec2(0.001), vec2(0.999))) * 0.12;
  c += texture(uFrom, clamp(uv - vec2(texel.x, 0.0), vec2(0.001), vec2(0.999))) * 0.12;
  c += texture(uFrom, clamp(uv + vec2(0.0, texel.y), vec2(0.001), vec2(0.999))) * 0.12;
  c += texture(uFrom, clamp(uv - vec2(0.0, texel.y), vec2(0.001), vec2(0.999))) * 0.12;
  c += texture(uFrom, clamp(uv + texel, vec2(0.001), vec2(0.999))) * 0.08;
  c += texture(uFrom, clamp(uv - texel, vec2(0.001), vec2(0.999))) * 0.08;
  c += texture(uFrom, clamp(uv + vec2(texel.x, -texel.y), vec2(0.001), vec2(0.999))) * 0.08;
  return c;
}

vec4 frostTo(vec2 uv, vec2 texel) {
  vec4 c = texture(uTo, clamp(uv, vec2(0.001), vec2(0.999))) * 0.28;
  c += texture(uTo, clamp(uv + vec2(texel.x, 0.0), vec2(0.001), vec2(0.999))) * 0.12;
  c += texture(uTo, clamp(uv - vec2(texel.x, 0.0), vec2(0.001), vec2(0.999))) * 0.12;
  c += texture(uTo, clamp(uv + vec2(0.0, texel.y), vec2(0.001), vec2(0.999))) * 0.12;
  c += texture(uTo, clamp(uv - vec2(0.0, texel.y), vec2(0.001), vec2(0.999))) * 0.12;
  c += texture(uTo, clamp(uv + texel, vec2(0.001), vec2(0.999))) * 0.08;
  c += texture(uTo, clamp(uv - texel, vec2(0.001), vec2(0.999))) * 0.08;
  c += texture(uTo, clamp(uv + vec2(texel.x, -texel.y), vec2(0.001), vec2(0.999))) * 0.08;
  return c;
}

void main() {
  vec2 frag = FlutterFragCoord().xy;
  vec2 uv = frag / max(uSize, vec2(1.0));
  float t = clamp(uProgress, 0.0, 1.0);
  vec2 dir = uDirection;
  if (length(dir) < 0.001) {
    dir = vec2(1.0, 0.0);
  }
  dir = normalize(dir);
  float axis = dot(uv - vec2(0.5), dir) + 0.5;
  float band = mix(-0.22, 1.22, t);
  float width = 0.16;
  float dist = axis - band;

  vec2 texel = 2.4 / max(uSize, vec2(1.0));
  float lens = exp(-dist * dist / (width * width));
  vec2 bend = dir * lens * 0.045;
  vec2 chroma = dir * lens * 0.012;

  vec4 fromC = texture(uFrom, clamp(uv, vec2(0.001), vec2(0.999)));
  vec4 toC = texture(uTo, clamp(uv, vec2(0.001), vec2(0.999)));
  float swapped = smoothstep(-0.02, 0.02, -dist);
  vec4 base = mix(fromC, toC, swapped);

  vec4 glassFrom = frostFrom(uv + bend, texel);
  vec4 glassTo = frostTo(uv - bend, texel);
  vec4 glass = mix(glassFrom, glassTo, swapped);
  glass.r = mix(glass.r, texture(uFrom, clamp(uv + bend + chroma, vec2(0.001), vec2(0.999))).r, lens * (1.0 - swapped));
  glass.b = mix(glass.b, texture(uTo, clamp(uv - bend - chroma, vec2(0.001), vec2(0.999))).b, lens * swapped);

  vec4 mixed = mix(base, glass, lens);
  float rim = smoothstep(width, 0.0, abs(dist)) * 0.35;
  mixed.rgb += vec3(1.0) * rim * 0.18 * mixed.a;
  mixed.rgb += uColor.rgb * rim * 0.12 * mixed.a;
  if (t <= 0.001) {
    mixed = fromC;
  }
  if (t >= 0.999) {
    mixed = toC;
  }
  fragColor = mixed;
}
