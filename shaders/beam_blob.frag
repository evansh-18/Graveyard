#version 460 core
// Port of BorderBeamKit (c) 2026 Jakub Antalik, MIT. See LICENSE_THIRD_PARTY.
#include <flutter/runtime_effect.glsl>
precision highp float;

uniform vec4 uA;    // box width, box height, radius, borderWidth
uniform vec4 uB;    // geomKind, edgeMaskPx, wrapCorners, opacity
uniform vec4 uC;    // blobCount, radialEnabled, radialMidPos, radialMidAlpha
uniform vec4 uRad;  // radial mask: cx, cy, rx, ry
uniform vec3 uCm0;
uniform vec3 uCm1;
uniform vec3 uCm2;
// 4 per blob: (rx, ry, cx, cy), (r, g, b, a0), (p1, a1, p2, a2), (p3, vertical, 0, 0)
uniform vec4 uBlobs[52];

const float PI = 3.14159265359;
out vec4 fragColor;

float roundedRectSDF(vec2 p, vec2 halfSize, float radius) {
  vec2 q = abs(p) - halfSize + radius;
  return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - radius;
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

// Distance along a rounded-rect border: x = clockwise arc length from top
// centre, y = distance inside the border, z = perimeter.
vec3 borderPathCoord(vec2 rel, vec2 halfSize, float r) {
  float ex = max(halfSize.x - r, 0.0);
  float ey = max(halfSize.y - r, 0.0);
  float arc = 0.5 * PI * r;
  float P = 4.0 * ex + 4.0 * ey + 4.0 * arc;
  float x = rel.x, y = rel.y;
  float ax = abs(x), ay = abs(y);
  if (ax > ex && ay > ey) {
    vec2 v = rel - vec2(x < 0.0 ? -ex : ex, y < 0.0 ? -ey : ey);
    float d = r - length(v);
    float a, base;
    if (x >= 0.0 && y < 0.0) { a = atan(v.x, -v.y); base = ex; }
    else if (x >= 0.0) { a = atan(v.y, v.x); base = ex + arc + 2.0 * ey; }
    else if (y >= 0.0) { a = atan(-v.x, v.y); base = 3.0 * ex + 2.0 * arc + 2.0 * ey; }
    else { a = atan(-v.y, -v.x); base = 3.0 * ex + 3.0 * arc + 4.0 * ey; }
    return vec3(base + r * clamp(a, 0.0, 0.5 * PI), d, P);
  }
  bool vertBand = ax > ex ? true : (ay > ey ? false : (halfSize.x - ax) < (halfSize.y - ay));
  if (vertBand) {
    if (x >= 0.0) return vec3(ex + arc + (y + ey), halfSize.x - x, P);
    return vec3(3.0 * ex + 3.0 * arc + 2.0 * ey + (ey - y), x + halfSize.x, P);
  }
  if (y < 0.0) return vec3(x >= 0.0 ? x : P + x, y + halfSize.y, P);
  return vec3(ex + 2.0 * arc + 2.0 * ey + (ex - x), halfSize.y - y, P);
}

float stopAlpha(float t, float a0, float p1, float a1, float p2, float a2, float p3) {
  if (t >= p3) return 0.0;
  if (t <= 0.0) return a0;
  if (t < p1) return mix(a0, a1, t / max(p1, 0.0001));
  if (t < p2) return mix(a1, a2, (t - p1) / max(p2 - p1, 0.0001));
  return mix(a2, 0.0, (t - p2) / max(p3 - p2, 0.0001));
}

// geomKind: 0 = border ring, 1 = rounded-rect fill, 2 = no mask.
void main() {
  vec2 position = FlutterFragCoord().xy;
  vec2 size = uA.xy;
  float radius = uA.z, borderWidth = uA.w, edgeMaskPx = uB.y;
  int kind = int(uB.x + 0.5);
  bool wrap = uB.z > 0.5;
  vec2 center = size * 0.5;
  vec2 rel = position - center;
  fragColor = vec4(0.0);

  float geom = 1.0;
  if (kind != 2) {
    geom = 1.0 - smoothstep(-1.0, 0.0, roundedRectSDF(rel, center, radius));
    if (kind != 1) {
      float innerSDF = roundedRectSDF(rel, center - borderWidth, max(radius - borderWidth, 0.0));
      geom -= 1.0 - smoothstep(-1.0, 0.0, innerSDF);
    }
    if (geom <= 0.0) return;
  }

  vec3 pathP = vec3(0.0);
  if (wrap) pathP = borderPathCoord(rel, center, radius);

  float mask = 1.0;
  if (kind == 1 && edgeMaskPx > 0.0) {
    if (wrap) {
      mask *= clamp(1.0 - pathP.y / edgeMaskPx, 0.0, 1.0);
    } else {
      float ev = max(1.0 - position.y / edgeMaskPx, 1.0 - (size.y - position.y) / edgeMaskPx);
      float eh = max(1.0 - position.x / edgeMaskPx, 1.0 - (size.x - position.x) / edgeMaskPx);
      mask *= clamp(max(ev, 0.0) + max(eh, 0.0), 0.0, 1.0);
    }
  }

  // Radial window (line beam).
  if (uC.y > 0.5) {
    float t = length((position - uRad.xy) / max(uRad.zw, vec2(0.001)));
    float midPos = uC.z, midAlpha = uC.w;
    float m = 0.0;
    if (t < midPos) m = mix(1.0, midAlpha, t / max(midPos, 0.0001));
    else if (t < 1.0) m = mix(midAlpha, 0.0, (t - midPos) / max(1.0 - midPos, 0.0001));
    mask *= m;
  }
  if (mask <= 0.001) return;

  vec4 acc = vec4(0.0);
  for (int k = 0; k < 13; k++) {
    if (float(12 - k) >= uC.x) continue;
    vec4 shape = uBlobs[(12 - k) * 4];
    vec4 color = uBlobs[(12 - k) * 4 + 1];
    vec4 stops = uBlobs[(12 - k) * 4 + 2];
    vec4 tail = uBlobs[(12 - k) * 4 + 3];
    float rx = max(shape.x, 0.001);
    float ry = max(shape.y, 0.001);
    float t;
    if (wrap) {
      vec3 pathC = borderPathCoord(shape.zw - center, center, radius);
      float ds = pathP.x - pathC.x;
      ds -= pathP.z * floor(ds / max(pathP.z, 0.0001) + 0.5);
      float dd = pathP.y - pathC.y;
      bool vertical = tail.y > 0.5;
      t = length(vec2(ds / (vertical ? ry : rx), dd / (vertical ? rx : ry)));
    } else {
      t = length((position - shape.zw) / vec2(rx, ry));
    }
    float alpha = stopAlpha(t, color.a, stops.x, stops.y, stops.z, stops.w, tail.x);
    if (alpha <= 0.0) continue;
    acc = srcOver(vec4(color.rgb * alpha, alpha), acc);
  }

  acc = colorFilter(acc);
  if (acc.a > 0.0001) {
    float finalA = acc.a * geom * mask * clamp(uB.w, 0.0, 1.0);
    fragColor = vec4(acc.rgb / acc.a * finalA, finalA);
  }
}
