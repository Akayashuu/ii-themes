#version 440
#extension GL_GOOGLE_include_directive : enable

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float side;
    float grain;
    float veil;
    vec2 extent;
    vec4 glades;
};

layout(binding = 1) uniform sampler2D source;

#include "pixels.glsl"
#include "edge.glsl"

const float SHORE = 0.72;
const float SHADE = 26.0;

float within(vec2 glade, float along) {
    return smoothstep(0.0, SHADE, along - glade.x) * smoothstep(0.0, SHADE, glade.y - along);
}

void main() {
    vec2 cell = floor(qt_TexCoord0 * extent / grain);
    vec2 place = unfold((cell + 0.5) * grain, extent, side);
    float open = max(within(glades.xy, place.x), within(glades.zw, place.x));
    float cover = mix(veil, 1.0, open) * (1.0 - smoothstep(SHORE, 1.0, place.y / breadth(extent, side)));
    if (grain > 1.5)
        cover = clamp(floor(cover * 5.0 + centred(cell)) / 5.0, 0.0, 1.0);
    fragColor = texture(source, qt_TexCoord0) * cover * qt_Opacity;
}
