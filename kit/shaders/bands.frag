#version 440
#extension GL_GOOGLE_include_directive : enable
#define OWN_UNIFORMS float front; float wobble;
#include "ribbon.glsl"

const float THICKNESS = 2.0;

void main() {
    vec2 cell = floor(qt_TexCoord0 * extent / grain);
    float lane = floor((surfaceAt(cell.x * grain) + wobble * sin(cell.x * grain * 0.024)) / grain + 0.5);
    float wave = mod(floor((cell.x + time) / 6.0), 2.0);
    float band = floor((cell.y - lane + floor(descent / grain + 0.5) - wave) / THICKNESS);
    float behind = front / grain - cell.x;
    float vigour = behind > 0.0 ? 1.0 - 0.65 * pow(behind * grain / extent.x, 3.0) : 0.25;
    fragColor = band >= 0.0 && band < dyes ? vec4(dye(band), 1.0) * vigour * qt_Opacity : vec4(0.0);
}
