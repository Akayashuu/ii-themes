#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float phase;
    float beat;
    float grain;
    float girth;
    float lean;
    float heat;
    float ember;
    vec2 extent;
    vec2 centre;
    float pallor;
};

const float INNER = 2.7;
const float OUTER = 9.6;
const float CREST = 7.0;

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

float lane(float ring, float angle) {
    float radius = max(INNER, ring / 5.0);
    float turns = fract(angle / 6.2831853 + phase * 0.55 / pow(radius, 1.5) + hash(vec2(ring, 3.0)));
    float place = turns * 14.0;
    float from = floor(place);
    float part = smoothstep(0.0, 1.0, place - from);
    return mix(hash(vec2(ring, from)), hash(vec2(ring, mod(from + 1.0, 14.0))), part);
}

float streaks(float radius, float angle) {
    float ring = radius * 5.0;
    float from = floor(ring);
    return mix(lane(from, angle), lane(from + 1.0, angle), fract(ring));
}

vec3 blaze(float warmth) {
    vec3 tone = mix(vec3(0.16, 0.02, 0.01), vec3(0.72, 0.17, 0.05), smoothstep(0.0, 0.35, warmth));
    tone = mix(tone, vec3(1.0, 0.56, 0.22), smoothstep(0.3, 0.62, warmth));
    tone = mix(tone, vec3(1.0, 0.86, 0.62), smoothstep(0.58, 0.85, warmth));
    return mix(tone, vec3(1.0, 0.98, 0.94), smoothstep(0.82, 1.1, warmth));
}

vec4 disk(vec3 hit) {
    float radius = length(hit.xz);
    if (radius < INNER || radius > OUTER)
        return vec4(0.0);
    float angle = atan(hit.z, hit.x);
    float weave = streaks(radius, angle);
    float body = smoothstep(INNER, INNER + 0.7, radius) * (1.0 - smoothstep(CREST, OUTER, radius));
    float near = smoothstep(0.5, -2.5, hit.z);
    float crest = exp(-pow((radius - CREST) * mix(2.6, 1.5, near), 2.0)) * mix(1.0, 0.16, near);
    float core = exp(-pow((radius - INNER - 0.9) * 0.75, 2.0));
    float beam = 1.0 - 0.12 * hit.x / OUTER;
    float warmth = (0.46 + weave * 0.24 + core * mix(0.3, 0.42, near) + near * 0.16 + crest * 0.62) * beam * (0.82 + heat * 0.28);
    float cover = clamp(body * (0.62 + weave * 0.4) * mix(1.0, 1.0 - smoothstep(5.5, 9.0, radius) * 0.7, near) + crest * 0.8, 0.0, 1.0);
    return vec4(blaze(warmth * mix(0.45, 1.0, smoothstep(0.0, 0.5, body + crest))), cover);
}

vec3 heaven(vec2 cell, vec2 p, float span) {
    float far = length(p * vec2(0.62, 1.0));
    float haze = cloud(p * 0.7 + vec2(phase * 0.004, 0.0));
    float wisps = cloud(vec2(atan(p.y, p.x) * 2.2 - far * 0.9 + phase * 0.01, far * 1.6));
    vec3 tone = mix(vec3(0.20, 0.055, 0.035), vec3(0.0, 0.13, 0.16), smoothstep(1.6, 4.4, far + haze * 1.4 + p.x * 0.18));
    tone *= 0.35 + haze * 0.95;
    tone += vec3(0.62, 0.17, 0.06) * exp(-max(0.0, far - 1.2) * 1.25) * (0.35 + wisps * 0.9);
    float seed = hash(cell);
    float shine = step(0.9965, seed);
    float twinkle = 0.55 + 0.45 * sin(beat * 0.12 + seed * 9000.0);
    tone += vec3(0.8, 0.86, 0.9) * shine * twinkle * (0.35 + hash(cell + 5.0) * 0.8);
    vec2 patch_ = floor(cell / span);
    vec2 within = mod(cell, span) - span * (0.15 + 0.7 * vec2(hash(patch_ + 3.0), hash(patch_ + 17.0)));
    within.x += within.y * (hash(patch_ + 29.0) - 0.5) * 1.6;
    float galaxy = step(0.9, hash(patch_ + 41.0)) * (0.5 + 0.5 * hash(patch_ + 53.0));
    tone += vec3(0.42, 0.55, 0.6) * galaxy * exp(-dot(within, within) / 5.0);
    return tone;
}

float bayer(vec2 cell) {
    vec2 fine = mod(cell, 2.0);
    vec2 broad = floor(mod(cell, 4.0) / 2.0);
    float small = mod(fine.x * 2.0 + fine.y * 3.0, 4.0);
    float large = mod(broad.x * 2.0 + broad.y * 3.0, 4.0);
    return (small * 4.0 + large + 0.5) / 16.0;
}

void main() {
    vec2 cell = floor(qt_TexCoord0 * extent / grain);
    vec2 raw = ((cell + 0.5) * grain - centre) / girth;
    raw.y = -raw.y;
    vec2 p = vec2(raw.x * cos(lean) + raw.y * sin(lean), raw.y * cos(lean) - raw.x * sin(lean));
    float reach = length(p);
    vec3 colour = vec3(0.0);
    float veil = 1.0;
    bool fallen = false;

    if (reach < 5.2) {
        const float rise = 0.17;
        vec3 forward = vec3(0.0, -sin(rise), cos(rise));
        vec3 upward = vec3(0.0, cos(rise), sin(rise));
        vec3 place = vec3(p.x * 2.6, 0.0, 0.0) + upward * p.y * 2.6 - forward * 15.0;
        vec3 heading = forward;
        vec3 spin = cross(place, heading);
        float momentum = dot(spin, spin);
        for (int index = 0; index < 110; index++) {
            float radius = length(place);
            if (radius < 1.02) {
                fallen = true;
                break;
            }
            if (radius > 15.5 && dot(place, heading) > 0.0)
                break;
            float stride = clamp(radius * 0.1, 0.07, 1.1);
            heading += -1.5 * momentum * place / pow(radius, 5.0) * stride;
            vec3 next = place + heading * stride;
            if (place.y * next.y < 0.0) {
                vec4 matter = disk(mix(place, next, place.y / (place.y - next.y)));
                colour += matter.rgb * matter.a * veil;
                veil *= 1.0 - matter.a;
                if (veil < 0.02)
                    break;
            }
            place = next;
        }
    }

    if (!fallen)
        colour += heaven(cell, p, 64.0) * veil * mix(0.3, 1.0, smoothstep(1.0, 1.75, reach));
    float ring = exp(-pow((reach - 1.0) * girth / grain * 0.75, 2.0));
    colour += vec3(1.0, 0.82, 0.62) * ring * 0.75;
    float flare = exp(-pow(p.y * 3.4, 2.0)) * exp(-pow((abs(p.x) - 1.08) * 2.6, 2.0));
    float outside = smoothstep(0.93, 1.03, reach);
    colour += vec3(1.0, 0.62, 0.42) * flare * 0.5 * outside;
    colour += vec3(0.85, 0.3, 0.1) * exp(-pow(p.y * 2.2, 2.0)) * exp(-abs(p.x) * 0.55) * 0.18 * step(0.02, reach - 1.0);
    colour = mix(colour, colour * vec3(1.15, 0.45, 0.4), ember);
    float grey = dot(colour, vec3(0.42, 0.42, 0.16));
    colour = mix(colour, vec3(grey * 1.12), pallor);
    colour /= max(1.0, mix(1.0, max(colour.r, max(colour.g, colour.b)), 0.6));
    float levels = 11.0;
    colour = floor(clamp(colour, 0.0, 1.0) * levels + bayer(cell)) / levels;
    fragColor = vec4(colour, 1.0) * qt_Opacity;
}
