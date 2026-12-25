#version 460 core
// Graveyard Portals — liquid ripple reveal.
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

vec4 sampleFrom(vec2 uv) {
  return texture(uFrom, clamp(uv, vec2(0.001), vec2(0.999)));
}

vec4 sampleTo(vec2 uv) {
  return texture(uTo, clamp(uv, vec2(0.001), vec2(0.999)));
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
  float waveR = t * maxR * 1.18;
  vec2 delta = frag - origin;
  float dist = length(delta);
  vec2 dir = dist > 0.001 ? delta / dist : vec2(0.0, 1.0);

  float crest = dist - waveR;
  float envelope = exp(-crest * crest / 380.0);
  float ripple = sin(crest * 0.085) * envelope;
  float fade = 1.0 - t * 0.35;
  vec2 refract = dir * ripple * 18.0 * fade / max(uSize, vec2(1.0));

  vec2 fromUv = uv + refract * 1.15;
  vec2 toUv = uv - refract * 0.85;
  vec4 fromC = sampleFrom(fromUv);
  vec4 toC = sampleTo(toUv);

  float edge = 22.0 + 10.0 * (1.0 - t);
  float reveal = 1.0 - smoothstep(waveR - edge, waveR + edge * 0.35, dist);
  float highlight = envelope * (0.35 + 0.65 * abs(ripple));
  vec4 mixed = mix(fromC, toC, reveal);
  mixed.rgb += uColor.rgb * highlight * 0.28 * mixed.a;
  mixed.rgb += vec3(1.0) * highlight * 0.12 * mixed.a;
  fragColor = mixed;
}
