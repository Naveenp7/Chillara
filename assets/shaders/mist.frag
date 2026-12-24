#version 460 core
#include <flutter/runtime_effect.glsl>

// Soft drifting mist, used for fog on the map.
uniform vec2 uSize;
uniform float uTime;
uniform vec4 uColor;

out vec4 fragColor;

float hash(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float noise(vec2 p) {
  vec2 i = floor(p), f = fract(p);
  f = f * f * (3.0 - 2.0 * f);
  return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}

void main() {
  vec2 p = FlutterFragCoord().xy / uSize.x * 5.0;
  float n = noise(p + vec2(uTime * 0.12, 0.0)) * 0.6 + noise(p * 2.1 - vec2(uTime * 0.09, uTime * 0.05)) * 0.4;
  float a = uColor.a * (0.72 + 0.28 * n);
  fragColor = vec4(mix(uColor.rgb, vec3(1.0), n * 0.6) * a, a);
}
