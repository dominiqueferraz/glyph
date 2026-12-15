#include <flutter/runtime_effect.glsl>
precision highp float;

uniform vec2 center;
uniform float cell;
uniform float clockTime;
uniform float front;
uniform float back;
uniform float density;
uniform float surface;
uniform float seed;
uniform vec3 spread;
uniform float lip;
out vec4 fragColor;

// Each plume carries the same three tapered strokes. Moving water changes
// their length and opacity. A warm film opens the fan into nearby air.
float wisp(vec2 p, float side, float shift, float width) {
  float space = max(.0, surface-front);
  float offset = (side == 0. ? min(.46,.20*space) : .04) * shift;
  float a = front - .058 + .09 * abs(side) + offset;
  // Outer tips turn around the lower corner of a neighbouring pane.
  a += max(0.,lip-a) * smoothstep(.25,.5,shift) * abs(side);
  float b = max(a+.05,min(surface,back + .72 - .075 * abs(side) + offset));
  float u = clamp((p.y - a) / (b - a), 0., 1.);
  float wave = (p.y + .8 * clockTime) * 5.6 + seed + .54 * side;
  float spine = side * (.19 + .36 * shift) + .066 * sin(wave)
                + .018 * sin(1.9 * wave + side);
  float radius = width * sin(3.141593 * u);
  float aa = .58 / cell;
  return smoothstep(0., aa * 2., radius) *
         (1. - smoothstep(radius - aa, radius + aa, abs(p.x - spine)));
}

void main() {
  vec2 p = (FlutterFragCoord().xy - center) / cell;
  float left = wisp(p, -1., spread.x, .064);
  float middle = wisp(p, 0., spread.y, .081);
  float right = wisp(p, 1., spread.z, .064);
  float fade = smoothstep(0., .14, surface - p.y) * density;
  float alpha = (.49 * (left + right) + .64 * middle) * fade;
  fragColor = vec4(vec3(.38, .43, .52) * alpha, alpha);
}
