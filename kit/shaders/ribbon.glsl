layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float time;
    float grain;
    float descent;
    float horizon;
    float swing;
    float stops;
    float dyes;
    vec2 extent;
    OWN_UNIFORMS
};

layout(binding = 1) uniform sampler2D relief;
layout(binding = 2) uniform sampler2D palette;

float heightOf(float place) {
    vec2 bytes = texture(relief, vec2((place + 0.5) / stops, 0.5)).rg * 255.0;
    return (floor(bytes.x + 0.5) * 256.0 + floor(bytes.y + 0.5)) / 65535.0;
}

float levelAt(float x) {
    float last = stops - 1.0;
    float place = clamp(x / max(1.0, extent.x) * stops - 0.5, 0.0, last);
    float from = max(0.0, min(last - 1.0, floor(place)));
    return mix(heightOf(from), heightOf(min(last, from + 1.0)), smoothstep(0.0, 1.0, place - from));
}

float surfaceAt(float x) {
    return horizon + (0.5 - levelAt(x)) * swing;
}

vec3 dye(float place) {
    return texture(palette, vec2((place + 0.5) / dyes, 0.5)).rgb;
}
