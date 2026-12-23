#version 440
#extension GL_GOOGLE_include_directive : enable

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float grain;
    float flank;
    float veil;
    vec2 extent;
    vec4 ground;
};

layout(binding = 1) uniform sampler2D source;

#include "pixels.glsl"

const float CREST = 0.3;

void main() {
    vec2 cell = floor(qt_TexCoord0 * extent / grain);
    vec2 place = (cell + 0.5) * grain;
    float sides = smoothstep(0.0, flank, min(place.x, extent.x - place.x));
    float cover = sides * smoothstep(0.0, CREST, place.y / extent.y);
    if (grain > 1.5)
        cover = clamp(floor(cover * 5.0 + centred(cell)) / 5.0, 0.0, 1.0);
    vec3 tone = mix(texture(source, qt_TexCoord0).rgb, ground.rgb, veil);
    fragColor = vec4(tone, 1.0) * cover * qt_Opacity;
}
