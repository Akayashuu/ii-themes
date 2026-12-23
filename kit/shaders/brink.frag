#version 440
#extension GL_GOOGLE_include_directive : enable

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float side;
    float grain;
    float swirl;
    float heat;
    float middle;
    float reach;
    float rise;
    float bend;
    vec2 extent;
    vec4 tint;
    vec4 blaze;
};

#include "pixels.glsl"
#include "edge.glsl"

const float HALO = 15.0;
const float THREAD = 7.0;

float tone(float level) {
    return level < 2.0 ? 0.16 : level < 3.0 ? 0.36 : level < 4.0 ? 0.62 : level < 5.0 ? 0.85 : 1.0;
}

void main() {
    vec2 cell = floor(qt_TexCoord0 * extent / grain);
    vec2 place = unfold((cell + 0.5) * grain, extent, side);
    float along = place.x - middle;
    vec2 share = vec2(abs(along) / reach, place.y / rise);
    float girth = pow(pow(share.x, bend) + pow(share.y, bend), 1.0 / bend);
    vec2 slope = pow(share, vec2(bend - 1.0)) * pow(max(girth, 0.001), 1.0 - bend) / vec2(reach, rise);
    float gap = (girth - 1.0) / max(length(slope), 0.0001);
    if (gap < 0.0) {
        fragColor = vec4(vec3(0.0), 1.0) * qt_Opacity;
        return;
    }
    float ring = 1.0 - smoothstep(grain, grain * 2.5, gap);
    float bearing = atan(place.y, along) * 5.0;
    float halo = pow(max(0.0, 1.0 - gap / HALO), 1.7) * (0.62 + 0.38 * sin(bearing - swirl + gap * 0.35));
    float approach = max(0.0, 1.0 - max(0.0, abs(along) - reach) / (reach * 2.4));
    float thread = THREAD * (0.35 + approach * approach);
    float stream = max(0.0, 1.0 - place.y / thread) * approach;
    float flow = abs(along) * 0.09 + swirl * 1.6;
    float knots = 0.35 + 0.65 * noise(vec2(flow, place.y * 0.4 + step(0.0, along) * 40.0));
    float strength = max(ring * 1.3, max(halo * (0.55 + heat * 0.45), stream * knots * 1.15));
    float level = floor(strength * 5.0 + bayer(cell) - 0.35);
    fragColor = level > 0.0 ? vec4(mix(tint.rgb, blaze.rgb, tone(level)) * tone(level), 1.0) * qt_Opacity : vec4(0.0);
}
