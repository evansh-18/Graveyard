#version 460 core
// Graveyard Portals — circular ink reveal with a wobbly organic edge.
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
  for (int i = 0; i < 4; i++) {
    v += a * noise(p);
    p = p * 2.07 + vec2(1.7, 9.2);
    a *= 0.5;
  }
  return v;
}

void main() {
  vec2 frag = FlutterFragCoord().xy;
  vec2 uv = frag / max(uSize, vec2(1.0));
  vec2 origin = uOrigin;
  float maxR = 0.0;
  maxR = max(maxR, length(origin - vec2(0.0, 0.0)));
  maxR = max(maxR, length(origin - vec2(uSize.x, 0.0)));
  maxR = max(maxR, length(origin - vec2(0.0, uSize.y)));
  maxR = max(maxR, length(origin - uSize));
  float t = clamp(uProgress, 0.0, 1.0);
  float baseR = t * maxR * 1.22;
  vec2 delta = frag - origin;
  float dist = length(delta);
  float angle = atan(delta.y, delta.x);
  float wobble = fbm(vec2(angle * 1.7, t * 3.4)) * 28.0 * (0.35 + 0.65 * (1.0 - t));
  wobble += sin(angle * 6.0 + t * 8.0) * 7.0 * (1.0 - t);
  float edgeR = baseR + wobble;
  float softness = 16.0 + 18.0 * (1.0 - t);
  float reveal = 1.0 - smoothstep(edgeR - softness, edgeR + softness * 0.25, dist);

  vec4 fromC = texture(uFrom, clamp(uv, vec2(0.001), vec2(0.999)));
  vec4 toC = texture(uTo, clamp(uv, vec2(0.001), vec2(0.999)));
  vec4 mixed = mix(fromC, toC, reveal);

  float rim = exp(-pow(dist - edgeR, 2.0) / 90.0) * (1.0 - t) * 0.55;
  mixed.rgb = mix(mixed.rgb, uColor.rgb * mixed.a, rim * 0.45);
  mixed.rgb += vec3(0.08, 0.06, 0.12) * rim * mixed.a;
  fragColor = mixed;
}
