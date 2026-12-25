#version 460 core
// Graveyard Portals — shared squircle hero with background blur and dim.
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
    float n = 4.4;
    vec2 u = max(q, vec2(0.0)) / max(r, 0.001);
    float d = pow(pow(u.x, n) + pow(u.y, n), 1.0 / n);
    return (d - 1.0) * r;
  }
  return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

vec4 blurFrom(vec2 uv, vec2 texel, float amount) {
  vec4 c = texture(uFrom, clamp(uv, vec2(0.001), vec2(0.999))) * 0.2;
  float s = amount;
  c += texture(uFrom, clamp(uv + vec2(texel.x * s, 0.0), vec2(0.001), vec2(0.999))) * 0.12;
  c += texture(uFrom, clamp(uv - vec2(texel.x * s, 0.0), vec2(0.001), vec2(0.999))) * 0.12;
  c += texture(uFrom, clamp(uv + vec2(0.0, texel.y * s), vec2(0.001), vec2(0.999))) * 0.12;
  c += texture(uFrom, clamp(uv - vec2(0.0, texel.y * s), vec2(0.001), vec2(0.999))) * 0.12;
  c += texture(uFrom, clamp(uv + texel * s, vec2(0.001), vec2(0.999))) * 0.08;
  c += texture(uFrom, clamp(uv - texel * s, vec2(0.001), vec2(0.999))) * 0.08;
  c += texture(uFrom, clamp(uv + vec2(texel.x, -texel.y) * s, vec2(0.001), vec2(0.999))) * 0.08;
  c += texture(uFrom, clamp(uv + vec2(-texel.x, texel.y) * s, vec2(0.001), vec2(0.999))) * 0.08;
  return c;
}

void main() {
  vec2 frag = FlutterFragCoord().xy;
  vec2 uv = frag / max(uSize, vec2(1.0));
  float t = clamp(uProgress, 0.0, 1.0);
  vec4 rect = uOriginRect;
  if (rect.z <= rect.x || rect.w <= rect.y) {
    rect = vec4(uOrigin - vec2(48.0, 36.0), uOrigin + vec2(48.0, 36.0));
  }
  vec2 cardC = vec2((rect.x + rect.z) * 0.5, (rect.y + rect.w) * 0.5);
  vec2 cardH = vec2(max((rect.z - rect.x) * 0.5, 8.0), max((rect.w - rect.y) * 0.5, 8.0));
  vec2 heroC = mix(cardC, uSize * 0.5, t);
  vec2 heroH = mix(cardH, uSize * 0.5, t);
  float heroR = mix(max(uRadius, min(cardH.x, cardH.y) * 0.36), 0.0, t);

  vec2 texel = 3.2 / max(uSize, vec2(1.0));
  vec4 bg = blurFrom(uv, texel, mix(0.4, 7.5, t));
  bg.rgb *= mix(1.0, 0.42, t);
  bg.rgb = mix(bg.rgb, uColor.rgb * bg.a, t * 0.08);

  float sdf = squircleSdf(frag - heroC, heroH, heroR);
  float mask = 1.0 - smoothstep(-1.2, 1.6, sdf);

  vec2 local = (frag - (heroC - heroH)) / max(heroH * 2.0, vec2(1.0));
  vec4 hero = texture(uTo, clamp(local, vec2(0.001), vec2(0.999)));
  vec4 fullTo = texture(uTo, clamp(uv, vec2(0.001), vec2(0.999)));
  hero = mix(hero, fullTo, smoothstep(0.82, 1.0, t));

  vec4 mixed = mix(bg, hero, mask);
  float rim = exp(-abs(sdf) * 0.12) * (1.0 - t) * 0.4;
  mixed.rgb += uColor.rgb * rim * mixed.a;
  if (t <= 0.001) {
    mixed = texture(uFrom, clamp(uv, vec2(0.001), vec2(0.999)));
  }
  if (t >= 0.999) {
    mixed = fullTo;
  }
  fragColor = mixed;
}
