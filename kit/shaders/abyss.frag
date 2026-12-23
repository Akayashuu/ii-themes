#version 440
#extension GL_GOOGLE_include_directive : enable

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float swirl;
    float grain;
    float core;
    float reach;
    float tilt;
    vec2 extent;
    vec2 centre;
    vec4 tint;
};

#include "pixels.glsl"

const float ARCH = 6.0;

float tone(float strength) {
    if (strength < 2.0)
        return 0.14;
    if (strength < 3.0)
        return 0.34;
    return strength < 4.0 ? 0.62 : 1.0;
}

void main() {
    vec2 cell = floor(qt_TexCoord0 * extent / grain);
    vec2 p = cell - centre;
    bool within = abs(p.y) <= core && dot(p, p) <= core * core + core * 0.6;
    fragColor = vec4(0.0, 0.0, 0.0, within ? 1.0 : 0.0) * qt_Opacity;
    float brink = floor(core * 1.25 + 0.5);
    float round_ = length(p);
    float tilted = length(vec2(p.x, p.y * tilt));
    bool front = tilted > brink && tilted < reach && (p.y >= 0.0 || round_ > core);
    if (round_ <= core && !(front && p.y > 0.0))
        return;
    float arch = round_ > core && round_ < core + ARCH ? 1.0 - (round_ - core) / (ARCH + 1.0) : 0.0;
    float glow = front ? 1.15 * (1.0 - sqrt((tilted - brink) / (reach - brink))) + 0.12 : 0.0;
    float strength = max(glow, arch) * (front ? 1.0 - p.x / reach * 0.35 : 0.85);
    if (glow <= 0.05 && arch <= 0.0)
        return;
    float phase = atan(front ? p.y * tilt : p.y, p.x) * 2.0 + (front ? tilted * 0.3 : 0.0);
    float lit = floor(strength * (0.66 + 0.34 * sin(phase - swirl)) * 4.0 + bayer(cell) - 0.2);
    if (lit > 0.0)
        fragColor = vec4(tint.rgb * tone(lit), 1.0) * qt_Opacity;
}
