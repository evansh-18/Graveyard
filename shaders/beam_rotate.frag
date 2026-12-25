#version 460 core
// Port of BorderBeamKit (c) 2026 Jakub Antalik, MIT. See LICENSE_THIRD_PARTY.
// Corner geometry uses a continuous superellipse squircle to match Graveyard's
// RoundedSuperellipseBorder / ClipRSuperellipse.
#include <flutter/runtime_effect.glsl>
precision highp float;

uniform vec4 uA;      // width, height, beamAngle (turns), cornerRadius
uniform vec4 uB;      // borderWidth, layerKind, edgeMaskPx, opacity
uniform vec4 uC;      // blobCount, bgStops, maskStops, bgIsBlack
uniform vec4 uShadow; // premultiplied
uniform float uShadowBlur;
uniform vec3 uCm0;
uniform vec3 uCm1;
uniform vec3 uCm2;
uniform vec4 uBlobs[18]; // 2 per blob: (rx, ry, cxFrac, cyFrac), rgba
uniform vec2 uBg[13];    // conic gradient stops (position, alpha)
uniform vec2 uMask[10];  // conic beam-window stops

const float PI = 3.14159265359;
out vec4 fragColor;

// Flutter RSuperellipse exponent grows with size/radius. Fit to the engine
// lookup (ratio 2 → n 2, ratio 5 → n 6.43).
float squircleN(vec2 halfSize, float radius) {
  float a = min(halfSize.x, halfSize.y);
  float ratio = a * 2.0 / max(radius, 0.001);
  return clamp(1.48 * ratio - 0.96, 2.0, 8.0);
}

// Continuous-corner squircle SDF. Straight edges match a rounded rect; the
// corner uses a superellipse so the beam follows ClipRSuperellipse.
float squircleSDF(vec2 p, vec2 halfSize, float radius) {
  float r = min(max(radius, 0.0), min(halfSize.x, halfSize.y));
  vec2 q = abs(p) - halfSize + r;
  if (r <= 0.001) {
    vec2 d = abs(p) - halfSize;
    return length(max(d, 0.0)) + min(max(d.x, d.y), 0.0);
  }
  if (q.x > 0.0 && q.y > 0.0) {
    float n = squircleN(halfSize, r);
    vec2 u = max(q, vec2(0.0)) / r;
    float d = pow(pow(u.x, n) + pow(u.y, n), 1.0 / n);
    return (d - 1.0) * r;
  }
  return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

// Premultiplied source-over.
vec4 srcOver(vec4 src, vec4 dst) { return src + dst * (1.0 - src.a); }

// CSS filter chain (hue-rotate, brightness, saturate) as a 3x3 matrix.
vec4 colorFilter(vec4 acc) {
  if (acc.a > 0.0001) {
    vec3 rgb = acc.rgb / acc.a;
    vec3 o = vec3(dot(uCm0, rgb), dot(uCm1, rgb), dot(uCm2, rgb));
    acc.rgb = clamp(o, 0.0, 1.0) * acc.a;
  }
  return acc;
}

// layerKind: 0 = stroke ring, 1 = inner glow, 2 = bloom ring.

float bgAlpha(float t) {
  vec2 prev = uBg[0];
  if (t <= prev.x) return prev.y;
  for (int i = 1; i < 13; i++) {
    if (float(i) >= uC.y) break;
    vec2 cur = uBg[i];
    if (t <= cur.x) {
      float f = cur.x > prev.x ? (t - prev.x) / (cur.x - prev.x) : 0.0;
      return mix(prev.y, cur.y, f);
    }
    prev = cur;
  }
  return prev.y;
}

float maskAlpha(float t) {
  vec2 prev = uMask[0];
  if (t <= prev.x) return prev.y;
  for (int i = 1; i < 10; i++) {
    if (float(i) >= uC.z) break;
    vec2 cur = uMask[i];
    if (t <= cur.x) {
      float f = cur.x > prev.x ? (t - prev.x) / (cur.x - prev.x) : 0.0;
      return mix(prev.y, cur.y, f);
    }
    prev = cur;
  }
  return prev.y;
}

// CSS conic angle: 0 at the top, clockwise, as a fraction of a turn.
float conicFraction(vec2 p, vec2 center) {
  vec2 d = p - center;
  return fract(atan(d.x, -d.y) / (2.0 * PI) + 1.0);
}

void main() {
  vec2 position = FlutterFragCoord().xy;
  vec2 size = uA.xy;
  float radius = uA.w, borderWidth = uB.x, edgeMaskPx = uB.z;
  int kind = int(uB.y + 0.5);
  vec2 center = size * 0.5;
  vec2 rel = position - center;
  fragColor = vec4(0.0);

  float outerSDF = squircleSDF(rel, center, radius);
  float geom = 1.0 - smoothstep(-1.0, 0.0, outerSDF);
  if (kind != 1) {
    float innerSDF = squircleSDF(rel, center - borderWidth, max(radius - borderWidth, 0.0));
    geom -= 1.0 - smoothstep(-1.0, 0.0, innerSDF);
  }
  if (geom <= 0.0) return;

  float t = fract(conicFraction(position, center) - uA.z);
  float mask = uC.z > 0.5 ? maskAlpha(t) : 1.0;

  // Inner layer: solid at the edges, fading out edgeMaskPx inward.
  if (kind == 1 && edgeMaskPx > 0.0) {
    float ev = max(1.0 - position.y / edgeMaskPx, 1.0 - (size.y - position.y) / edgeMaskPx);
    float eh = max(1.0 - position.x / edgeMaskPx, 1.0 - (size.x - position.x) / edgeMaskPx);
    mask *= clamp(max(ev, 0.0) + max(eh, 0.0), 0.0, 1.0);
  }
  if (mask <= 0.001) return;

  // Blob stack: the first blob is on top, so composite last to first.
  vec4 acc = vec4(0.0);
  for (int k = 0; k < 9; k++) {
    if (float(8 - k) >= uC.x) continue;
    vec4 shape = uBlobs[(8 - k) * 2];
    vec4 color = uBlobs[(8 - k) * 2 + 1];
    vec2 radii = max(shape.xy, vec2(0.001));
    float d = length((position - shape.zw * size) / radii);
    float alpha = color.a * clamp(1.0 - d, 0.0, 1.0);
    if (alpha <= 0.0) continue;
    acc = srcOver(vec4(color.rgb * alpha, alpha), acc);
  }

  // Conic highlight (or bloom ring) on top of the blobs.
  if (uC.y > 0.5) {
    float a = bgAlpha(t);
    vec3 rgb = uC.w > 0.5 ? vec3(0.0) : vec3(1.0);
    acc = srcOver(vec4(rgb * a, a), acc);
  }

  // Inset shadow.
  if (kind == 1 && uShadow.a > 0.0 && uShadowBlur > 0.0) {
    float fall = clamp(1.0 - (-outerSDF) / (uShadowBlur + 1.0), 0.0, 1.0);
    float a = uShadow.a * fall * fall;
    acc = srcOver(vec4(uShadow.rgb * a, a), acc);
  }

  acc = colorFilter(acc);
  if (acc.a > 0.0001) {
    float finalA = acc.a * geom * mask * clamp(uB.w, 0.0, 1.0);
    fragColor = vec4(acc.rgb / acc.a * finalA, finalA);
  }
}
