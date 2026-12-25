#version 460 core
// Graveyard Portals — macOS-style genie squeeze into a target rect.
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
    float n = 4.0;
    vec2 u = max(q, vec2(0.0)) / max(r, 0.001);
    float d = pow(pow(u.x, n) + pow(u.y, n), 1.0 / n);
    return (d - 1.0) * r;
  }
  return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

void main() {
  vec2 frag = FlutterFragCoord().xy;
  vec2 uv = frag / max(uSize, vec2(1.0));
  float t = clamp(uProgress, 0.0, 1.0);
  vec4 rect = uOriginRect;
  if (rect.z <= rect.x || rect.w <= rect.y) {
    rect = vec4(uOrigin - vec2(28.0), uOrigin + vec2(28.0));
  }
  vec2 targetC = vec2((rect.x + rect.z) * 0.5, (rect.y + rect.w) * 0.5);
  vec2 targetH = vec2(max((rect.z - rect.x) * 0.5, 8.0), max((rect.w - rect.y) * 0.5, 8.0));

  vec4 toC = texture(uTo, clamp(uv, vec2(0.001), vec2(0.999)));
  vec4 fromC = texture(uFrom, clamp(uv, vec2(0.001), vec2(0.999)));

  // Forward: outgoing sheet squeezes into the target. Reverse is the same
  // curve driven by 1-t from the route / switcher.
  float pinch = t;
  float y = uv.y;
  float rail = pow(clamp(y, 0.0, 1.0), mix(1.0, 2.4, pinch));
  float width = mix(uSize.x, targetH.x * 2.0, rail * pinch);
  float cx = mix(uSize.x * 0.5, targetC.x, rail * pinch);
  float top = mix(0.0, rect.y, pinch * 0.15);
  float bottom = mix(uSize.y, rect.w, pinch);
  float localY = (frag.y - top) / max(bottom - top, 1.0);

  float left = cx - width * 0.5;
  float inside = step(left, frag.x) * step(frag.x, left + width) *
      step(top, frag.y) * step(frag.y, bottom) * step(0.0, localY) *
      step(localY, 1.0);

  vec2 srcUv = vec2(
    (frag.x - left) / max(width, 1.0),
    clamp(localY, 0.0, 1.0)
  );
  vec4 warped = texture(uFrom, clamp(srcUv, vec2(0.001), vec2(0.999)));

  // Soft curved rails.
  float edge = min(frag.x - left, left + width - frag.x);
  float railMask = smoothstep(0.0, 2.4, edge) * inside;

  vec4 mixed = mix(toC, warped, railMask * (1.0 - smoothstep(0.92, 1.0, t)));

  vec2 local = frag - targetC;
  float sdf = squircleSdf(local, targetH, max(uRadius, 10.0));
  float inTarget = 1.0 - smoothstep(-1.0, 1.2, sdf);
  mixed = mix(mixed, mix(warped, fromC, 0.15), inTarget * smoothstep(0.78, 1.0, t));
  mixed.rgb += uColor.rgb * (1.0 - railMask) * pinch * 0.04 * mixed.a;
  fragColor = mixed;
}
