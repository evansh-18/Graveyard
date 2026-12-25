#version 460 core
// Graveyard Portals — procedural burn / dissolve with an ember edge.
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

float noise(vec2 p) {
  vec2 i = floor(p);
  vec2 f = fract(p);
  f = f * f * (3.0 - 2.0 * f);
  float a = hash(i);
  float b = hash(i + vec2(1.0, 0.0));
  float c = hash(i + vec2(0.0, 1.0));
  float d = hash(i + vec2(1.0, 1.0));
  return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

float fbm(vec2 p) {
  float v = 0.0;
  float a = 0.5;
  for (int i = 0; i < 5; i++) {
    v += a * noise(p);
    p = p * 2.11 + vec2(3.1, 1.7);
    a *= 0.5;
  }
  return v;
}

void main() {
  vec2 frag = FlutterFragCoord().xy;
  vec2 uv = frag / max(uSize, vec2(1.0));
  float t = clamp(uProgress, 0.0, 1.0);
  vec2 originUv = uOrigin / max(uSize, vec2(1.0));
  float n = fbm(uv * 6.5 + originUv * 1.8);
  n = mix(n, fbm(uv * 14.0 - t), 0.28);
  float threshold = t * 1.12 - 0.06;
  float burned = smoothstep(threshold - 0.045, threshold + 0.02, n);

  vec4 fromC = texture(uFrom, clamp(uv, vec2(0.001), vec2(0.999)));
  vec4 toC = texture(uTo, clamp(uv, vec2(0.001), vec2(0.999)));
  vec4 mixed = mix(toC, fromC, burned);

  float edge = 1.0 - smoothstep(0.0, 0.09, abs(n - threshold));
  edge *= step(0.001, t) * step(t, 0.999);
  vec3 ember = mix(uColor.rgb, vec3(1.0, 0.72, 0.38), 0.35);
  mixed.rgb += ember * edge * 0.95 * mixed.a;
  mixed.rgb += vec3(1.0, 0.9, 0.7) * edge * edge * 0.35 * mixed.a;
  fragColor = mixed;
}
