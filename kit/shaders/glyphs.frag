#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float count;
    float time;
    vec2 grid;
    vec2 cell;
};

layout(binding = 1) uniform sampler2D cells;
layout(binding = 2) uniform sampler2D letters;

float scatter(vec3 seed) {
    vec3 p = fract(seed * vec3(0.1031, 0.1030, 0.0973));
    p += dot(p, p.yzx + 33.33);
    return fract((p.x + p.y) * p.z);
}

void main() {
    vec2 place = qt_TexCoord0 * grid;
    vec2 slot = floor(place);
    vec4 ink = texture(cells, (slot + 0.5) / grid);
    float change = floor((time + slot.x * 5.0 + slot.y * 11.0) / 14.0);
    float letter = floor(scatter(vec3(slot, change)) * count);
    vec2 within = (floor(fract(place) * cell) + 0.5) / cell;
    fragColor = ink * texture(letters, vec2((letter + within.x) / count, within.y)).a * qt_Opacity;
}
