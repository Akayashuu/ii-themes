#version 440
#extension GL_GOOGLE_include_directive : enable

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float side;
    float grain;
    vec2 extent;
    vec4 ground;
};

#include "pixels.glsl"
#include "edge.glsl"

const float SOLID = 0.94;
const float SHORE = 0.66;

void main() {
    vec2 cell = floor(qt_TexCoord0 * extent / grain);
    vec2 place = unfold((cell + 0.5) * grain, extent, side);
    float cover = SOLID * (1.0 - smoothstep(SHORE, 1.0, place.y / breadth(extent, side)));
    if (grain > 1.5)
        cover = min(SOLID, floor(cover * 4.0 + centred(cell)) / 4.0);
    fragColor = vec4(ground.rgb, 1.0) * cover * qt_Opacity;
}
