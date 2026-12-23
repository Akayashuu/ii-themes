#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float beat;
    float travel;
    float shore;
    float heat;
    float hearth;
    vec2 extent;
    vec4 pitch;
    vec4 umber;
    vec4 blood;
    vec4 ember;
    vec4 gold;
    vec4 core;
};

float bayer(vec2 cell) {
    vec2 fine = mod(cell, 2.0);
    vec2 broad = floor(mod(cell, 4.0) / 2.0);
    return (mod(fine.x * 2.0 + fine.y * 3.0, 4.0) * 4.0 + mod(broad.x * 2.0 + broad.y * 3.0, 4.0)) / 16.0;
}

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
    return noise(p) * 0.5 + noise(p * 2.1 + 7.3) * 0.3 + noise(p * 4.3 + 19.1) * 0.2;
}

vec3 ramp(float light, vec2 cell) {
    float tone = floor(clamp(light, 0.0, 1.0) * 5.0 + bayer(cell) * 0.96);
    if (tone < 1.0)
        return pitch.rgb;
    if (tone < 2.0)
        return umber.rgb;
    if (tone < 3.0)
        return blood.rgb;
    if (tone < 4.0)
        return ember.rgb;
    return tone < 5.0 ? gold.rgb : core.rgb;
}

float smoke(vec2 cell) {
    float height = (shore - cell.y) / max(1.0, shore);
    vec2 drift = vec2(cell.x * 0.016 + beat * 0.004, height * 3.4 - beat * 0.006);
    float billow = cloud(drift + cloud(drift * 1.7 + beat * 0.003) * 1.6);
    float reach = abs(cell.x - hearth) / extent.x;
    float glow = exp(-height * 3.2) * (0.62 + heat * 0.25) * (1.0 - reach * 0.7);
    float halo = 0.30 * exp(-(reach * reach * 16.0 + (height - 0.45) * (height - 0.45) * 7.0));
    return glow * (0.35 + billow) + halo * (0.3 + billow) + smoothstep(0.55, 0.85, billow) * 0.16;
}

float lava(vec2 cell) {
    float depth = (cell.y - shore + 1.5) / max(1.0, extent.y - shore);
    float far = 1.0 / (0.12 + depth * 0.9);
    vec2 flow = vec2((cell.x - hearth) * 0.028 * far + travel * 0.006, far * 3.4 + travel * 0.012);
    float crust = cloud(flow * vec2(1.0, 1.9) + cloud(flow * 0.7 - travel * 0.004) * 1.3);
    float crack = 1.0 - smoothstep(0.0, 0.15, abs(crust - 0.5));
    float calm = smoothstep(0.03, 0.34, depth);
    float mirror = exp(-abs(cell.x - hearth) / extent.x * 9.0) * 0.32;
    float shimmer = 0.05 * sin(cell.y * 1.3 - beat * 0.35 + cell.x * 0.05);
    return 0.13 + mix(0.24, crack * (0.5 + heat * 0.28), calm) + mirror + shimmer + exp(-depth * 11.0) * 0.32;
}

float sparks(vec2 cell) {
    float light = 0.0;
    for (int layer = 0; layer < 3; layer++) {
        float seed = float(layer) * 17.0;
        float pace = 0.35 + float(layer) * 0.22;
        vec2 swept = vec2(cell.x + 5.0 * sin(cell.y * 0.045 + beat * 0.03 + seed), cell.y + floor(beat * pace));
        vec2 lot = floor(swept / vec2(31.0, 37.0));
        vec2 home = floor(vec2(hash(lot + seed), hash(lot + seed + 5.0)) * vec2(30.0, 36.0));
        vec2 off = abs(floor(mod(swept, vec2(31.0, 37.0))) - home);
        if (off.x + off.y < 0.5 && hash(lot + seed + 9.0) < 0.3 + heat * 0.35)
            light = max(light, 0.55 + 0.4 * hash(lot + floor(beat * 0.2)));
    }
    return light * smoothstep(0.0, 0.35, cell.y / max(1.0, shore));
}

void main() {
    vec2 cell = floor(qt_TexCoord0 * extent);
    float light = cell.y < shore ? max(smoke(cell), sparks(cell)) : lava(cell);
    fragColor = vec4(ramp(light, cell), 1.0) * qt_Opacity;
}
