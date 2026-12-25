#version 460 core
// Graveyard Portals — page curl with shading, highlight, and cast shadow.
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

const float PI = 3.14159265359;

void main() {
  vec2 frag = FlutterFragCoord().xy;
  vec2 uv = frag / max(uSize, vec2(1.0));
  float t = clamp(uProgress, 0.0, 1.0);
  vec2 dir = uDirection;
  if (length(dir) < 0.001) {
    dir = vec2(-1.0, 0.0);
  }
  dir = normalize(dir);

  // Curl axis travels from the trailing edge toward the origin side.
  float axis = mix(1.15, -0.18, t);
  float curlWidth = 0.18;
  vec4 fromC = texture(uFrom, clamp(uv, vec2(0.001), vec2(0.999)));
  vec4 toC = texture(uTo, clamp(uv, vec2(0.001), vec2(0.999)));

  float x = mix(uv.x, uv.y, abs(dir.y) > abs(dir.x) ? 1.0 : 0.0);
  if (dir.x > 0.0 || dir.y > 0.0) {
    x = 1.0 - x;
  }

  vec4 mixed = toC;
  if (x > axis + curlWidth) {
    mixed = fromC;
  } else if (x > axis) {
    float local = (x - axis) / curlWidth;
    float angle = local * PI;
    float curlX = axis + sin(angle) * curlWidth;
    vec2 curlUv = uv;
    if (abs(dir.x) >= abs(dir.y)) {
      curlUv.x = dir.x < 0.0 ? curlX : 1.0 - curlX;
    } else {
      curlUv.y = dir.y < 0.0 ? curlX : 1.0 - curlX;
    }
    vec4 back = texture(uFrom, clamp(curlUv, vec2(0.001), vec2(0.999)));
    float shade = 0.45 + 0.55 * cos(angle);
    float highlight = pow(sin(angle), 8.0);
    mixed = back * shade;
    mixed.rgb += vec3(1.0) * highlight * 0.28 * mixed.a;
    mixed.rgb = mix(mixed.rgb, uColor.rgb * mixed.a, 0.06);
  } else {
    float shadow = smoothstep(axis - 0.16, axis, x) * (1.0 - t * 0.25);
    mixed.rgb *= 1.0 - shadow * 0.38;
  }

  if (t <= 0.001) {
    mixed = fromC;
  }
  if (t >= 0.999) {
    mixed = toC;
  }
  fragColor = mixed;
}
