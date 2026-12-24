#version 460 core
#include <flutter/runtime_effect.glsl>

// The backwater. Fills everything below a gently moving surface.
uniform vec2 uSize;
uniform float uTime;
uniform float uLevel;   // surface height in pixels from the top
uniform float uTilt;    // slope of the surface
uniform float uSlosh;   // extra wave height after a movement
uniform float uFront;   // 0 behind the island, 1 in front of it
uniform vec4 uTop;
uniform vec4 uDeep;

out vec4 fragColor;

void main() {
  vec2 p = FlutterFragCoord().xy;
  float x = p.x / uSize.x;
  float dir = mix(1.0, -1.0, uFront);
  float t = uTime * dir;
  float wave = sin(x * 7.0 + t * 0.9) * 3.4 + sin(x * 13.0 - t * 1.3 + uFront * 2.0) * 1.7;
  wave *= 1.0 + uSlosh * 3.0;
  float surface = uLevel + wave + (x - 0.5) * uSize.x * uTilt + uFront * 13.0;
  float d = p.y - surface;
  if (d < -1.0) { fragColor = vec4(0.0); return; }
  float edge = smoothstep(-1.0, 1.0, d);
  float depth = clamp(d / (uSize.y * 0.34), 0.0, 1.0);
  vec4 c = mix(uTop, uDeep, depth);
  // Bright lip where light from the top left meets the surface.
  float lip = (1.0 - smoothstep(0.0, 5.0, d)) * 0.55;
  // Slow caustic ribbons.
  float r = sin(p.x * 0.028 + t * 0.7 + sin(p.y * 0.045 - t * 0.5) * 1.6) * sin(p.y * 0.07 + t * 0.35);
  float shine = smoothstep(0.62, 0.98, r) * 0.20 * (1.0 - depth) * smoothstep(3.0, 26.0, d);
  c.rgb = mix(c.rgb, vec3(1.0), clamp(lip + shine, 0.0, 0.8));
  c.a = min(1.0, c.a + lip * 0.4) * edge;
  fragColor = vec4(c.rgb * c.a, c.a);
}
