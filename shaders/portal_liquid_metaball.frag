#version 460 core
// Graveyard Portals — liquid metaball morph from a pill into a squircle.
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

float squircleSdf(vec2 p, vec2 halfSize, float radius) {
  float r = min(max(radius, 0.0), min(halfSize.x, halfSize.y));
  vec2 q = abs(p) - halfSize + r;
  if (q.x > 0.0 && q.y > 0.0) {
    float n = 4.2;
    vec2 u = max(q, vec2(0.0)) / max(r, 0.001);
    float d = pow(pow(u.x, n) + pow(u.y, n), 1.0 / n);
    return (d - 1.0) * r;
  }
  return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

float smin(float a, float b, float k) {
  float h = clamp(0.5 + 0.5 * (b - a) / max(k, 0.001), 0.0, 1.0);
  return mix(b, a, h) - k * h * (1.0 - h);
}

void main() {
  vec2 frag = FlutterFragCoord().xy;
  vec2 uv = frag / max(uSize, vec2(1.0));
  float t = clamp(uProgress, 0.0, 1.0);
  vec4 rect = uOriginRect;
  if (rect.z <= rect.x || rect.w <= rect.y) {
    rect = vec4(uOrigin - vec2(36.0, 18.0), uOrigin + vec2(36.0, 18.0));
  }
  vec2 fromC = vec2((rect.x + rect.z) * 0.5, (rect.y + rect.w) * 0.5);
  vec2 fromH = vec2(max((rect.z - rect.x) * 0.5, 10.0), max((rect.w - rect.y) * 0.5, 10.0));
  vec2 toC = uSize * 0.5;
  vec2 toH = uSize * 0.5;
  float destR = max(uRadius, 28.0);

  vec2 blobC = mix(fromC, toC, t);
  vec2 blobH = mix(fromH, toH, t);
  float blobR = mix(min(fromH.x, fromH.y), destR, t);
  float goo = mix(48.0, 8.0, t);

  float dFrom = squircleSdf(frag - fromC, fromH, min(fromH.x, fromH.y));
  float dTo = squircleSdf(frag - toC, toH, destR);
  float dBlob = squircleSdf(frag - blobC, blobH, blobR);
  float field = smin(dFrom, dBlob, goo);
  field = smin(field, dTo, goo * (0.4 + 0.6 * t));

  float mask = 1.0 - smoothstep(-2.0, 10.0 + 18.0 * (1.0 - t), field);
  vec4 fromSample = texture(uFrom, clamp(uv, vec2(0.001), vec2(0.999)));
  vec4 toSample = texture(uTo, clamp(uv, vec2(0.001), vec2(0.999)));
  vec4 mixed = mix(fromSample, toSample, smoothstep(0.18, 0.82, t));
  mixed = mix(fromSample, mixed, mask);
  mixed = mix(mixed, toSample, smoothstep(0.88, 1.0, t));

  float rim = exp(-abs(field) * 0.08) * (1.0 - abs(t * 2.0 - 1.0));
  mixed.rgb += uColor.rgb * rim * 0.35 * mixed.a;
  fragColor = mixed;
}
