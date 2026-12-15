#include <flutter/runtime_effect.glsl>
precision highp float;
uniform vec2 center;
uniform float cell;
uniform float time;
uniform float soften;
uniform float fall;
uniform float coating;
uniform float impactOffset;
uniform float drain;
uniform float settled;
uniform vec3 bead0;
uniform vec3 bead1;
uniform vec3 bead2;
uniform vec3 bead3;
uniform vec4 immersion;
uniform vec4 resting;
uniform float sheetWet;
uniform float warmth;
out vec4 fragColor;

float joinFluid(float a,float b,float k) {
  float h=max(k-abs(a-b),0.)/k;
  return min(a,b)-h*h*k*.25;
}
float boxDist(vec2 p,vec2 b,float r) {
  vec2 d=abs(p)-b+r;
  return min(max(d.x,d.y),0.)+length(max(d,0.))-r;
}
float ellipse(vec2 p, vec2 size) {
  return (length(p/size)-1.)*min(size.x,size.y);
}
float drop(vec2 p,vec3 b,float wet,float rest){
  if (b.z<=0.) return 10.;
  float spread=smoothstep(0.,1.,rest);
  vec2 q=p-b.xy-vec2(0.,.50*spread*b.z);
  float radius=max(.0001,b.z);
  float neck=smoothstep(0.,1.6,-q.y/radius);
  // Round off under water, then spread only on reaching a solid face.
  vec2 shape=mix(vec2(.72-.41*neck,1.54),vec2(.95,1.),wet);
  shape=mix(shape,vec2(1.42,.50),spread);
  return ellipse(q,shape*radius);
}
float field(vec2 p) {
  float t=time;
  float r=soften;
  vec2 q=p;
  // Keep the hanging lip continuous through release. Narrow the sides
  // during free fall and tuck the lip into the leading edge at impact.
  float flight=smoothstep(0.,1.,fall);
  float belly=exp(-pow(abs(q.x+.12),2.)*32.);
  q.y-=r*(.125*belly+.038*sin(11.*q.x+2.*t))*(1.-flight)*smoothstep(-.19,.4,p.y);
  q.x+=r*.024*sin(7.*p.y-3.*t);
  q.y+=.048*flight;
  float d=boxDist(q,vec2(.495-.06*r-.088*flight,.49-.078*r-.066*flight),.02+.12*r+.16*flight);
  float pendant=ellipse(p-vec2(-.12+.07*flight,.38+.09*r-.28*flight),vec2(.10,.139)*(.15+.85*r));
  d=joinFluid(d,pendant,.09*r+.01);

  if (coating>0.) {
    // Local origin stays on the point of impact. Squash the crown over
    // the flame, then extend each shoulder down to its own draining tip.
    vec2 a=p+vec2(0.,impactOffset);
    float wrap=smoothstep(0.,.24,drain);
    float thin=smoothstep(.24,.84,drain);
    float lean=.019*sin(6.*t+4.*a.y);
    float x=a.x+lean;
    float arch=.39-.17*min(1.,x*x*8.);
    float thick=mix(.15,.055,thin);
    float cap=ellipse(vec2(x,a.y+arch-.08*thin),vec2(.42,thick));
    cap+=.18*smoothstep(.42,.76,drain);
    float side=sign(a.x);
    float reach=mix(-.22,.23+.45*drain,wrap);
    float tip=reach-.06*(1.-side)*sin(3.14159*wrap);
    float shoulder=-.24+.79*smoothstep(.36,.99,drain);
    float along=clamp((a.y-shoulder)/max(.02,tip-shoulder),0.,1.);
    float axis=.32-.108*thin*along+.023*sin(a.y*6.-t*4.+side);
    float radius=(.103+.023*side+.016*sin(6.*t+side))*
                 (1.-smoothstep(.62,1.,drain));
    float stream=length(vec2(abs(x)-axis,a.y-clamp(a.y,shoulder,max(shoulder,tip))))-radius;
    stream+=.075*smoothstep(.88,1.,drain);
    float skin=joinFluid(cap,stream,.086);
    d=mix(d,skin,coating);
    d=joinFluid(d,drop(p,bead0,immersion.x,resting.x),min(.078,bead0.z+.001));
    d=joinFluid(d,drop(p,bead1,immersion.y,resting.y),min(.063,bead1.z+.001));
    d=joinFluid(d,drop(p,bead2,immersion.z,resting.z),min(.057,bead2.z+.001));
    d=joinFluid(d,drop(p,bead3,immersion.w,resting.w),min(.068,bead3.z+.001));
  }
  if(settled>0.) {
    float puddle=ellipse(p-vec2(0.,.04),vec2(.47,.115));
    d=mix(d,puddle,settled);
  }
  return d;
}
void main() {
  vec2 p=(FlutterFragCoord().xy-center)/cell;
  float d=field(p);
  if(d>.02) { fragColor=vec4(0.); return; }
  vec4 distanceToDrop=vec4(length(p-bead0.xy),length(p-bead1.xy),
                           length(p-bead2.xy),length(p-bead3.xy));
  vec4 wet=immersion*(1.-smoothstep(vec4(.2),vec4(.32),distanceToDrop));
  float soak=max(sheetWet,max(max(wet.x,wet.y),max(wet.z,wet.w)));
  // Carry the pane's diagonal bands through the soft edge and runoff.
  // Use broad, flat facets so the smaller drops stay legible at phone size.
  float band = sin(13. * (p.x + p.y + .085 * sin(p.y * 5. - time * 2.)));
  float edge = smoothstep(-.035, -.012, d);
  vec3 amber = vec3(.98, .63, .10);
  vec3 gold = vec3(1., .81, .34);
  vec3 copper = vec3(.81, .32, .06);
  vec3 c = mix(amber, gold, smoothstep(.43, .6, band));
  c = mix(c, copper, edge);
  // Once the glass drains, anchor the facets to the moving drops. A fixed
  // border would swallow the smallest drop and shimmer as it falls.
  if (coating > 0.) {
    vec3 bead = distanceToDrop.x < distanceToDrop.y ? bead0 : bead1;
    if (distanceToDrop.z < length(p - bead.xy)) bead = bead2;
    if (distanceToDrop.w < length(p - bead.xy)) bead = bead3;
    vec2 q = (p - bead.xy) / max(bead.z, .001);
    float face = smoothstep(-.17, .12, q.x + .56 * q.y);
    vec3 glass = mix(amber, copper, face);
    c = mix(c, glass, 1. - smoothstep(1.6, 2., length(q)));
  }
  // The rim darkens first. Keep an amber core until the glass has
  // actually given up its heat. Leave a still reflection in the cold glass.
  float rim = smoothstep(-.078, -.006, d);
  float chill = 1. - smoothstep(.12, .71, warmth - .21 * rim);
  float glint = settled * smoothstep(.72, .85, sin(16. * (p.x + .65 * p.y)));
  vec3 slate = mix(vec3(.42,.40,.47),vec3(.75,.72,.78),glint);
  vec3 crust = mix(slate,vec3(.22,.21,.26),rim);
  c = mix(c, crust, chill);
  c = mix(c, vec3(.47,.55,.63), .16 * soak);
  float aa = .52 / cell;
  float alpha = (1. - smoothstep(-aa, aa, d)) * soften * (1. - .12 * soak);
  fragColor = vec4(c * alpha, alpha);
}
