#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float swirl;
    float grain;
    vec2 extent;
    vec2 centre;
    vec4 tint;
};

const float CORE = 27.0;
const float BRINK = 34.0;
const float REACH = 128.0;
const float DEPTH = 54.0;
const float TILT = 7.2;
const float LEAN = 0.12;

float bayer(vec2 cell) {
    vec2 fine = mod(cell, 2.0);
    vec2 broad = floor(mod(cell, 4.0) / 2.0);
    return (mod(fine.x * 2.0 + fine.y * 3.0, 4.0) * 4.0 + mod(broad.x * 2.0 + broad.y * 3.0, 4.0)) / 16.0;
}

float tone(float strength) {
    if (strength < 2.0)
        return 0.1;
    if (strength < 3.0)
        return 0.24;
    if (strength < 4.0)
        return 0.45;
    return strength < 5.0 ? 0.72 : 1.0;
}

void main() {
    vec2 cell = floor(qt_TexCoord0 * extent / grain);
    vec2 p = cell - centre;
    float rim = CORE + 1.0;
    fragColor = vec4(0.0, 0.0, 0.0, dot(p, p) <= rim * rim + rim * 0.6 ? 1.0 : 0.0) * qt_Opacity;
    if (abs(p.x) > REACH || abs(p.y) > DEPTH)
        return;
    float along = p.x * cos(LEAN) - p.y * sin(LEAN);
    float across = p.x * sin(LEAN) + p.y * cos(LEAN);
    float round_ = length(vec2(along, across));
    float tilted = length(vec2(along, across * TILT));
    bool front = tilted > BRINK && tilted < REACH && (across >= 0.0 || round_ > CORE + 1.0);
    if (round_ <= CORE && !(front && across > 0.0))
        return;
    float lens = round_ > CORE && round_ < CORE + 17.0 ? pow(1.0 - (round_ - CORE) / 17.0, 1.3) * (across < 0.0 ? 0.92 : 0.5) : 0.0;
    float ring = round_ > CORE && round_ < CORE + 2.0 ? 1.2 : 0.0;
    float glow = front ? 1.3 * pow(1.0 - (tilted - BRINK) / (REACH - BRINK), 1.15) : 0.0;
    float strength = max(glow, max(lens, ring)) * (1.0 - along / REACH * 0.42);
    if (strength <= 0.05)
        return;
    float phase = front ? atan(across * TILT, along) * 2.0 + tilted * 0.24 : atan(across, along) * 3.0 + round_ * 0.5;
    float lit = floor(strength * (0.7 + 0.3 * sin(phase - swirl)) * 5.0 + bayer(cell) - 0.3);
    if (lit > 0.0)
        fragColor = vec4(tint.rgb * tone(lit), 1.0) * qt_Opacity;
}
