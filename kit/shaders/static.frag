#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float beat;
    float seed;
    float mode;
    vec2 extent;
    vec4 tint;
};

float hash(vec2 p) {
    vec3 q = fract(vec3(p.xyx) * 0.1031);
    q += dot(q, q.yzx + 33.33);
    return fract((q.x + q.y) * q.z);
}

void main() {
    vec2 cell = floor(qt_TexCoord0 * extent);
    vec2 place = (cell + 0.5) / extent;
    float roll = fract(place.y - beat * 0.011 + seed);
    float grit = hash(cell + vec2(mod(beat, 97.0) * 13.0, seed * 71.0));
    vec3 colour;
    if (mode < 0.5) {
        float tear = step(0.93, hash(vec2(floor(cell.y / 2.0), floor(beat / 2.0) + seed)));
        float level = floor((grit * 0.75 + tear * 0.3) * 5.0) / 5.0;
        colour = mix(vec3(level * 0.62), tint.rgb * level, 0.4);
        colour *= roll > 0.86 ? 0.45 : 1.0;
    } else if (mode < 1.5) {
        float bar = floor(place.x * 7.0);
        vec3 tone = vec3(bar < 0.5 || bar == 1.0 || bar == 4.0 || bar == 5.0 ? 1.0 : 0.0, bar < 3.5 ? 1.0 : 0.0, bar == 0.0 || bar == 2.0 || bar == 4.0 || bar == 6.0 ? 1.0 : 0.0);
        tone = place.y > 0.72 ? (bar < 2.0 ? vec3(0.08, 0.16, 0.42) : bar < 3.0 ? vec3(0.95) : bar < 5.0 ? vec3(0.22, 0.05, 0.4) : vec3(0.05)) : tone * 0.72;
        colour = tone * (0.72 + 0.1 * grit) + 0.03;
        colour *= roll > 0.93 ? 0.7 : 1.0;
    } else {
        vec2 q = (place - 0.5) * vec2(extent.x / extent.y, 1.0);
        float reach = length(q);
        float line = min(mod(cell.x, 12.0), mod(cell.y, 12.0)) < 1.0 ? 0.3 : 0.1;
        line = abs(reach - 0.36) < 0.012 || abs(reach - 0.2) < 0.01 ? 0.85 : line;
        line = abs(q.x) < 0.006 || abs(q.y) < 0.006 ? 0.7 : line;
        float sweep = fract(atan(q.y, q.x) / 6.2831853 - beat * 0.008);
        line += reach < 0.36 ? smoothstep(0.75, 1.0, sweep) * 0.45 : 0.0;
        colour = tint.rgb * line * (0.88 + grit * 0.24);
        colour *= roll > 0.93 ? 0.75 : 1.0;
    }
    fragColor = vec4(colour, 1.0) * qt_Opacity;
}
