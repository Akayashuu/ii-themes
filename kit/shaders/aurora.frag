#version 440
#extension GL_GOOGLE_include_directive : enable
#define OWN_UNIFORMS float swell; float calm;
#include "ribbon.glsl"
#include "pixels.glsl"

const float SHADES = 4.0;
const float PARTING = 0.55;

void main() {
    vec2 cell = floor(qt_TexCoord0 * extent / grain);
    float crest = (4.0 + 3.0 * sin(cell.x * 0.05 + time * 0.04) + 2.0 * sin(cell.x * 0.14 - time * 0.06)) * swell;
    float vivid = 7.0 + levelAt(cell.x * grain) * 13.0 + 3.0 * sin(cell.x * 0.37 + time * 0.1);
    float reach = mix(vivid, 4.0, calm) * swell;
    float fall = (cell.y - crest) / reach;
    float shade = floor((1.0 - fall) * 3.0 + bayer(cell));
    bool lit = cell.y >= floor(crest) && fall < 1.0 && shade > 0.0;
    fragColor = lit ? vec4(dye(min(SHADES, shade) - 1.0 + (fall > PARTING ? SHADES : 0.0)), 1.0) * qt_Opacity : vec4(0.0);
}
