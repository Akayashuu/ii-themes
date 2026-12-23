#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float beat;
    float seed;
    float lakes;
    vec2 extent;
    vec4 deep;
    vec4 water;
    vec4 foam;
    vec4 shore;
    vec4 land;
    vec4 grove;
    vec4 hill;
};

float hash(vec2 p) {
    vec3 q = fract(vec3(p.xyx) * 0.1031);
    q += dot(q, q.yzx + 33.33);
    return fract((q.x + q.y) * q.z);
}

float noise(vec2 p) {
    vec2 cell = floor(p);
    vec2 part = fract(p);
    part = part * part * (3.0 - 2.0 * part);
    return mix(mix(hash(cell), hash(cell + vec2(1.0, 0.0)), part.x),
               mix(hash(cell + vec2(0.0, 1.0)), hash(cell + vec2(1.0, 1.0)), part.x), part.y);
}

float cloud(vec2 p) {
    return noise(p) * 0.55 + noise(p * 2.1 + 7.3) * 0.3 + noise(p * 4.3 + 19.1) * 0.15;
}

float bayer(vec2 cell) {
    vec2 fine = mod(cell, 2.0);
    vec2 broad = floor(mod(cell, 4.0) / 2.0);
    return (mod(fine.x * 2.0 + fine.y * 3.0, 4.0) * 4.0 + mod(broad.x * 2.0 + broad.y * 3.0, 4.0) + 0.5) / 16.0;
}

float height(vec2 cell) {
    vec2 margin = min(cell, extent - cell);
    float edge = min(margin.x, margin.y * 1.1);
    float bank = smoothstep(4.0, 30.0, edge + (cloud(cell / 17.0 + seed) - 0.5) * 34.0);
    float pond = smoothstep(0.66, 0.74, cloud(cell / 46.0 + seed * 3.1)) * lakes;
    return bank - pond;
}

void main() {
    vec2 cell = floor(qt_TexCoord0 * extent);
    float here = height(cell);
    vec3 colour;
    if (here > 0.5) {
        float below = height(cell + vec2(0.0, 3.0));
        float tuft = cloud(cell / 24.0 + seed * 7.0);
        float level = floor(clamp((tuft - 0.36) * 3.2, 0.0, 1.0) * 3.0 + bayer(cell) * 0.8);
        vec2 tile = floor(cell / 8.0);
        colour = land.rgb * (mod(tile.x + tile.y, 2.0) < 0.5 ? 1.0 : 0.965);
        colour = level >= 1.0 ? mix(land.rgb, grove.rgb, 0.45) : colour;
        colour = level >= 2.0 ? grove.rgb : colour;
        float rise = cloud(cell / 38.0 + seed * 13.0 + 40.0);
        colour = rise + bayer(cell) * 0.05 > 0.66 ? mix(colour, hill.rgb, 0.8) : colour;
        float speck = hash(cell + seed);
        colour = speck > 0.988 ? mix(colour, foam.rgb, 0.3) : speck < 0.012 ? colour * 0.86 : colour;
        colour = here < 0.8 ? shore.rgb * (hash(cell) > 0.93 ? 0.9 : 1.0) : colour;
        colour = below <= 0.5 ? shore.rgb * 0.62 : colour;
    } else {
        float swell = cloud(cell / vec2(14.0, 6.0) + vec2(beat * 0.012, beat * 0.004));
        float level = here * 1.7 + (swell - 0.5) * 0.35 + bayer(cell) * 0.12;
        colour = level > 0.34 ? mix(water.rgb, foam.rgb, 0.2) : level > 0.12 ? water.rgb : deep.rgb;
        float ripple = fract(here * 3.0 - beat * 0.012);
        colour = here > 0.1 && ripple > 0.86 && swell > 0.42 ? mix(water.rgb, foam.rgb, 0.7) : colour;
        colour = here > 0.42 ? foam.rgb : colour;
        float glint = hash(floor(cell / vec2(5.0, 1.0)) + floor(beat / 9.0));
        colour = glint > 0.996 ? mix(water.rgb, foam.rgb, 0.6) : colour;
    }
    fragColor = vec4(colour, 1.0) * qt_Opacity;
}
