#version 460 core
#include <flutter/runtime_effect.glsl>

// A drop of coloured liquid that stretches between two moving points.
uniform vec2 uSize;
uniform vec2 uLead;   // fast end
uniform vec2 uTail;   // slow end
uniform float uRadius;
uniform vec4 uColor;

out vec4 fragColor;

float smin(float a, float b, float k) {
  float h = clamp(0.5 + 0.5 * (b - a) / k, 0.0, 1.0);
  return mix(b, a, h) - k * h * (1.0 - h);
}

void main() {
  vec2 p = FlutterFragCoord().xy;
  float gap = distance(uLead, uTail);
  float stretch = clamp(gap / (uRadius * 5.0), 0.0, 1.0);
  float a = length(p - uLead) - uRadius * (1.0 - 0.18 * stretch);
  float b = length(p - uTail) - uRadius * (1.0 - 0.55 * stretch);
  // Neck: thins as the drop is pulled.
  vec2 ab = uTail - uLead;
  float t = clamp(dot(p - uLead, ab) / max(dot(ab, ab), 0.001), 0.0, 1.0);
  float neck = length(p - uLead - ab * t) - uRadius * mix(0.7, 0.16, stretch);
  float d = smin(smin(a, b, uRadius * 0.8), neck, uRadius * 0.6);
  float mask = 1.0 - smoothstep(-0.9, 0.9, d);
  // Light from the top left.
  float lit = clamp(dot(normalize(vec2(-0.6, -0.8)), (p - uLead) / uRadius), -1.0, 1.0);
  vec3 c = mix(uColor.rgb, vec3(1.0), 0.16 * max(lit, 0.0));
  float al = uColor.a * mask;
  fragColor = vec4(c * al, al);
}
