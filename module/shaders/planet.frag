#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float spin;
    float beat;
    float girth;
    float ringed;
    float twin;
    float prism;
    vec2 extent;
    vec2 centre;
    vec4 night;
    vec4 haze;
    vec4 sea;
    vec4 land;
    vec4 light;
    vec4 band;
};

float hash(vec2 p) {
    vec3 q = fract(vec3(p.xyx) * 0.1031);
    q += dot(q, q.yzx + 33.33);
    return fract((q.x + q.y) * q.z);
}

float hash3(vec3 p) {
    vec3 q = fract(p * 0.1031);
    q += dot(q, q.zyx + 31.32);
    return fract((q.x + q.y) * q.z);
}

float noise(vec3 p) {
    vec3 cell = floor(p);
    vec3 part = fract(p);
    part = part * part * (3.0 - 2.0 * part);
    vec2 step_ = vec2(0.0, 1.0);
    float low = mix(mix(hash3(cell), hash3(cell + step_.yxx), part.x), mix(hash3(cell + step_.xyx), hash3(cell + step_.yyx), part.x), part.y);
    float high = mix(mix(hash3(cell + step_.xxy), hash3(cell + step_.yxy), part.x), mix(hash3(cell + step_.xyy), hash3(cell + step_.yyy), part.x), part.y);
    return mix(low, high, part.z);
}

float cloud(vec3 p) {
    return noise(p) * 0.55 + noise(p * 2.1 + 7.3) * 0.3 + noise(p * 4.4 + 19.1) * 0.15;
}

float bayer(vec2 cell) {
    vec2 fine = mod(cell, 2.0);
    vec2 broad = floor(mod(cell, 4.0) / 2.0);
    return (mod(fine.x * 2.0 + fine.y * 3.0, 4.0) * 4.0 + mod(broad.x * 2.0 + broad.y * 3.0, 4.0) + 0.5) / 16.0;
}

vec3 hue(float place) {
    vec3 tone = clamp(abs(fract(place + vec3(0.0, 0.667, 0.333)) * 6.0 - 3.0) - 1.0, 0.0, 1.0);
    return mix(vec3(1.0), tone, 0.62);
}

vec4 globe(vec2 p, vec2 at, float size, vec2 cell, vec3 ocean, vec3 soil, float turn) {
    vec2 q = (p - at) / size;
    float reach = dot(q, q);
    if (reach > 1.0)
        return vec4(0.0);
    vec3 face = vec3(q, sqrt(1.0 - reach));
    float lean = 0.35;
    vec3 body = vec3(face.x * cos(lean) + face.y * sin(lean), face.y * cos(lean) - face.x * sin(lean), face.z);
    vec3 turned = vec3(body.x * cos(turn) + body.z * sin(turn), body.y, body.z * cos(turn) - body.x * sin(turn));
    float ground = cloud(turned * 2.3 + 4.0);
    vec3 tone = ground > 0.52 ? soil : ocean;
    tone = ground > 0.6 ? mix(soil, light.rgb, 0.35) : tone;
    tone = ground > 0.47 && ground <= 0.52 ? mix(ocean, light.rgb, 0.18) : tone;
    float wave = body.y * 3.0 + (noise(turned * vec3(2.0, 5.0, 2.0)) - 0.5) * 0.7;
    tone = mix(tone, hue(floor(wave * 2.0) / 12.0 + 0.45), prism);
    float veil = cloud(turned * vec3(2.0, 5.0, 2.0) + 30.0);
    tone = mix(tone, light.rgb, step(0.62, veil) * 0.6 * (1.0 - prism));
    float sun = dot(face, normalize(vec3(-0.62, -0.5, 0.6)));
    float level = floor(clamp(sun * 1.25 + 0.22, 0.0, 1.0) * 5.0 + bayer(cell) * 0.9) / 5.0;
    vec3 shaded = mix(mix(night.rgb, tone, 0.14), tone * 1.08, level);
    shaded = mix(shaded, light.rgb, smoothstep(0.82, 1.0, reach) * 0.35 * step(0.2, level));
    return vec4(shaded, 1.0);
}

vec4 girdle(vec2 p, vec2 cell) {
    float lean = -0.2;
    vec2 q = vec2(p.x * cos(lean) - p.y * sin(lean), p.y * cos(lean) + p.x * sin(lean));
    float reach = length(vec2(q.x, q.y / 0.24));
    if (reach < 1.38 || reach > 2.35)
        return vec4(0.0);
    float lane = floor((reach - 1.38) * 14.0);
    float grit = hash(vec2(lane, floor(atan(q.y / 0.24, q.x) * 26.0 + spin * 6.0)));
    float cover = lane == 6.0 || lane == 11.0 ? 0.0 : 0.55 + hash(vec2(lane, 2.0)) * 0.45;
    vec3 tone = mix(mix(band.rgb, light.rgb, hash(vec2(lane, 9.0)) * 0.6 + grit * 0.2), hue(lane / 14.0), prism);
    float shade = q.y < 0.0 && q.x > 0.1 && abs(q.y) < 0.5 && q.x < 1.7 ? 0.45 : 1.0;
    return vec4(tone * shade, step(bayer(cell), cover)) * (q.y > 0.0 ? 1.0 : -1.0);
}

vec3 heaven(vec2 cell, vec2 p) {
    float mist = cloud(vec3(p * 0.42, 3.0 + beat * 0.0006));
    float lane = exp(-pow((p.y + p.x * 0.32 + (mist - 0.5) * 2.2) * 0.62, 2.0));
    float thick = lane * smoothstep(0.34, 0.72, cloud(vec3(p * 0.9, 9.0)));
    float level = floor(thick * 6.0 + bayer(cell)) / 6.0;
    vec3 tone = mix(night.rgb, haze.rgb, level * 0.75);
    float seed = hash(cell);
    float shine = step(0.9955 - lane * 0.004, seed) * (0.35 + 0.65 * hash(cell + 5.0));
    return tone + light.rgb * shine * (0.6 + 0.4 * sin(beat * 0.12 + seed * 9000.0));
}

void main() {
    vec2 cell = floor(qt_TexCoord0 * extent);
    vec2 p = (cell + 0.5 - centre) / girth;
    vec3 colour = heaven(cell, p);
    float glow = exp(-max(0.0, length(p) - 1.0) * 3.2) * 0.5 * (1.0 - twin);
    colour += haze.rgb * floor(glow * 6.0 + bayer(cell)) / 6.0;

    if (twin > 0.5) {
        float turn = spin * 0.8;
        vec2 swing = vec2(cos(turn) * 1.02, sin(turn) * 0.26);
        float near = sin(turn);
        vec4 elder = globe(p, swing, 0.66 + near * 0.08, cell, sea.rgb, mix(sea.rgb, light.rgb, 0.3), spin);
        vec4 younger = globe(p, -swing, 0.66 - near * 0.08, cell, land.rgb, mix(land.rgb, light.rgb, 0.3), -spin);
        vec4 rear = near > 0.0 ? younger : elder;
        vec4 fore = near > 0.0 ? elder : younger;
        float bridge = exp(-pow((p.y - p.x * tan(0.0)) * 3.0, 2.0)) * exp(-p.x * p.x * 0.8);
        colour += mix(sea.rgb, land.rgb, 0.5) * floor(bridge * 4.0 + bayer(cell)) / 4.0 * 0.5;
        colour = mix(colour, rear.rgb, rear.a);
        colour = mix(colour, fore.rgb, fore.a);
    } else {
        vec4 ring = girdle(p, cell) * ringed;
        if (ring.a < 0.0)
            colour = mix(colour, -ring.rgb, -ring.a);
        vec4 body = globe(p, vec2(0.0), 1.0, cell, sea.rgb, land.rgb, spin);
        colour = mix(colour, body.rgb, body.a);
        if (ring.a > 0.0)
            colour = mix(colour, ring.rgb, ring.a);
    }
    fragColor = vec4(colour, 1.0) * qt_Opacity;
}
