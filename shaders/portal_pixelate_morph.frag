#version 460 core
// Graveyard Portals — pixelate morph. Peak quantization swaps the screens.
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

void main() {
  vec2 frag = FlutterFragCoord().xy;
  vec2 uv = frag / max(uSize, vec2(1.0));
  float t = clamp(uProgress, 0.0, 1.0);
  float peak = 1.0 - abs(t * 2.0 - 1.0);
  float cell = mix(1.0, 42.0, peak * peak);
  vec2 grid = max(uSize / cell, vec2(1.0));
  vec2 quantized = (floor(uv * grid) + 0.5) / grid;
  vec2 sampleUv = mix(uv, quantized, peak);

  vec4 fromC = texture(uFrom, clamp(sampleUv, vec2(0.001), vec2(0.999)));
  vec4 toC = texture(uTo, clamp(sampleUv, vec2(0.001), vec2(0.999)));
  float swap = smoothstep(0.46, 0.54, t);
  vec4 mixed = mix(fromC, toC, swap);

  float gridLine = 0.0;
  if (peak > 0.08) {
    vec2 f = fract(uv * grid);
    gridLine = (1.0 - smoothstep(0.0, 0.08, min(f.x, f.y))) * peak * 0.18;
  }
  mixed.rgb += uColor.rgb * gridLine * mixed.a;
  fragColor = mixed;
}
