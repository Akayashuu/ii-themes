#version 440
#extension GL_GOOGLE_include_directive : enable
#define OWN_UNIFORMS float flow; float girth; float lift; float wander; float body;
#include "ribbon.glsl"

const int STRANDS = 9;
const float MIDDLE = 4.0;

float strandAt(float x, float crest, float strand) {
    float spread = strand / float(STRANDS - 1) * 2.0 - 1.0;
    return crest + girth * spread * cos(x * 0.011 - flow + spread * 0.6) + girth * 0.4 * sin(x * 0.021 - flow * 1.4 + spread);
}

float crestAt(float x) {
    return surfaceAt(x) + lift + wander * sin(x * 0.017 + 0.8);
}

float over(float below, float above) {
    return below + (1.0 - below) * above;
}

vec3 sheen(float share) {
    float place = clamp(share, 0.0, 1.0) * (dyes - 1.0);
    return mix(dye(floor(place)), dye(min(dyes - 1.0, floor(place) + 1.0)), fract(place));
}

void main() {
    vec2 p = qt_TexCoord0 * extent;
    float y = p.y + descent;
    float crest = crestAt(p.x);
    float ahead = crestAt(p.x + 1.0);
    float dusk = clamp((p.y - horizon + swing * 0.5) / (extent.y - horizon + swing * 0.5), 0.0, 1.0);
    float cover = body * clamp(y - strandAt(p.x, crest, MIDDLE) + 0.5, 0.0, 1.0) * (1.0 - dusk);
    float edge = strandAt(p.x, crest, 0.0);
    for (int index = 0; index < STRANDS; index++) {
        float strand = float(index);
        float next = strandAt(p.x, crest, strand + 1.0);
        if (index < STRANDS - 1)
            cover = over(cover, 0.2 * clamp(min(y - min(edge, next), max(edge, next) - y) + 0.5, 0.0, 1.0));
        float slope = strandAt(p.x + 1.0, ahead, strand) - edge;
        cover = over(cover, 0.75 * clamp(1.0 - abs(y - edge) / sqrt(1.0 + slope * slope), 0.0, 1.0));
        edge = next;
    }
    fragColor = vec4(sheen(p.x / extent.x), 1.0) * cover * qt_Opacity;
}
