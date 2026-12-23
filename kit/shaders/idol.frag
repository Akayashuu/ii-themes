#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float beat;
    float girth;
    float guise;
    float waking;
    float fury;
    float roar;
    vec2 extent;
    vec2 centre;
    vec2 gaze;
    vec4 pitch;
    vec4 umber;
    vec4 blood;
    vec4 ember;
    vec4 gold;
    vec4 core;
};

const float HIDE = 0.0;
const float HORN = 1.0;
const float FIRE = 2.0;
const float BONE = 3.0;
const float SHADED = 4.0;
const float TAIL = 5.0;
const float FAR = 6.0;

const float JOINTS = 7.0;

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

vec3 ramp(float light, vec2 cell) {
    float tone = floor(clamp(light, 0.0, 1.0) * 5.0 + 0.2 + bayer(cell) * 0.6);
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

float melt(float a, float b, float reach) {
    float share = clamp(0.5 + 0.5 * (b - a) / reach, 0.0, 1.0);
    return mix(b, a, share) - reach * share * (1.0 - share);
}

float carve(float body, float hollow, float reach) {
    return -melt(-body, hollow, reach);
}

float ellipsoid(vec3 p, vec3 reach) {
    float near = length(p / reach);
    return near * (near - 1.0) / max(0.001, length(p / (reach * reach)));
}

float cone(vec3 p, vec3 from, vec3 to, float broad, float thin) {
    vec3 along = to - from;
    float share = clamp(dot(p - from, along) / dot(along, along), 0.0, 1.0);
    return length(p - from - along * share) - mix(broad, thin, share);
}

vec3 bend(vec3 a, vec3 b, vec3 c, vec3 d, float share) {
    float rest = 1.0 - share;
    return a * rest * rest * rest + b * 3.0 * rest * rest * share + c * 3.0 * rest * share * share + d * share * share * share;
}

float horn(vec3 p, vec3 a, vec3 b, vec3 c, vec3 d, float broad) {
    float near = FAR;
    vec3 from = a;
    for (float joint = 0.0; joint < JOINTS; joint++) {
        vec3 to = bend(a, b, c, d, (joint + 1.0) / JOINTS);
        vec3 along = to - from;
        float share = (joint + clamp(dot(p - from, along) / dot(along, along), 0.0, 1.0)) / JOINTS;
        vec3 heart = from + along * (share * JOINTS - joint);
        float ridge = 0.05 * broad * sin(share * 95.0) * (1.0 - share);
        near = min(near, length(p - heart) - broad * (1.0 - pow(share, 1.7)) - 0.006 + ridge);
        from = to;
    }
    return near;
}

float tail(vec3 p, vec3 a, vec3 b, vec3 c, vec3 d) {
    float near = FAR;
    vec3 from = a;
    for (float joint = 0.0; joint < JOINTS; joint++) {
        vec3 to = bend(a, b, c, d, (joint + 1.0) / JOINTS);
        near = min(near, cone(p, from, to, 0.075, 0.075) + joint * 0.004);
        from = to;
    }
    return near;
}

float wedge(vec2 p, vec2 a, vec2 b, vec2 c) {
    vec2 ab = b - a, bc = c - b, ca = a - c;
    vec2 pa = p - a, pb = p - b, pc = p - c;
    vec2 qa = pa - ab * clamp(dot(pa, ab) / dot(ab, ab), 0.0, 1.0);
    vec2 qb = pb - bc * clamp(dot(pb, bc) / dot(bc, bc), 0.0, 1.0);
    vec2 qc = pc - ca * clamp(dot(pc, ca) / dot(ca, ca), 0.0, 1.0);
    float turn = sign(ab.x * ca.y - ab.y * ca.x);
    vec2 near = min(min(vec2(dot(qa, qa), turn * (pa.x * ab.y - pa.y * ab.x)),
                        vec2(dot(qb, qb), turn * (pb.x * bc.y - pb.y * bc.x))),
                    vec2(dot(qc, qc), turn * (pc.x * ca.y - pc.y * ca.x)));
    return -sqrt(near.x) * sign(near.y);
}

float slab(vec3 p, float outline, float depth) {
    vec2 edge = vec2(outline, abs(p.z) - depth);
    return min(max(edge.x, edge.y), 0.0) + length(max(edge, 0.0)) - 0.03;
}

vec2 nearer(vec2 a, vec2 b) {
    return a.x < b.x ? a : b;
}

vec2 skull(vec3 p) {
    vec3 q = vec3(abs(p.x), p.yz);
    float head = ellipsoid(q - vec3(0.0, 0.22, -0.05), vec3(0.60, 0.56, 0.62));
    head = melt(head, ellipsoid(q - vec3(0.36, -0.10, 0.28), vec3(0.22, 0.17, 0.26)), 0.14);
    head = melt(head, cone(q, vec3(0.0, -0.18, 0.28), vec3(0.0, -0.74, 0.42), 0.35, 0.19), 0.18);
    head = melt(head, cone(q, vec3(0.03, 0.07, 0.62), vec3(0.50, 0.33, 0.38), 0.075, 0.11), 0.07);
    head = carve(head, ellipsoid(q - vec3(0.245, -0.015, 0.66), vec3(0.185, 0.145, 0.40)), 0.05);
    head = carve(head, cone(q, vec3(0.0, -0.10, 0.70), vec3(0.055, -0.25, 0.70), 0.02, 0.055), 0.03);
    float gape = 0.035 + 0.12 * roar;
    vec3 maw = q - vec3(0.0, -0.50 - 0.35 * q.x * q.x, 0.66);
    head = carve(head, ellipsoid(maw, vec3(0.25, gape, 0.34)), 0.03);
    vec2 body = vec2(head, HIDE);
    body = nearer(body, vec2(horn(q, vec3(0.38, 0.40, 0.05), vec3(1.25, 0.62, -0.10), vec3(1.65, 1.35, 0.20), vec3(0.84, 1.78, 0.40), 0.215), HORN));
    body = nearer(body, vec2(cone(q, vec3(0.0, -0.80, 0.48), vec3(0.0, -1.14, 0.56), 0.10, 0.01), HORN));
    float jag = min(cone(q, vec3(0.055, -0.45, 0.67), vec3(0.055, -0.54, 0.69), 0.032, 0.006),
                    cone(q, vec3(0.155, -0.46, 0.62), vec3(0.150, -0.62, 0.66), 0.042, 0.004));
    body = nearer(body, vec2(jag, BONE));
    body = nearer(body, vec2(ellipsoid(q - vec3(0.0, -0.50, 0.36), vec3(0.20, gape * 1.2, 0.12)), FIRE));
    vec3 eye = q - vec3(0.245 + gaze.x * sign(p.x) * 0.045, -0.03 + gaze.y * 0.03, 0.46);
    float slit = max(ellipsoid(eye, vec3(0.125, 0.10, 0.06)), eye.y - eye.x * 0.55 - 0.065 * waking + 0.045);
    return nearer(body, vec2(slit, waking > 0.05 ? FIRE : HIDE));
}

vec2 bolt(vec3 p) {
    vec3 q = vec3(abs(p.x), p.yz);
    float upper = wedge(p.xy, vec2(-0.03, 0.97), vec2(-0.03, -0.27), vec2(-0.97, -0.27)) - 0.02;
    float lower = wedge(p.xy, vec2(0.03, -0.97), vec2(0.03, 0.27), vec2(0.97, 0.27)) - 0.02;
    float left = slab(p, upper, 0.17);
    float right = slab(p, lower, 0.17);
    float face = min(left, right);
    vec3 eye = q - vec3(0.29, 0.06, 0.20);
    float brow = eye.y - eye.x * 0.50 - 0.10 * waking + 0.055;
    float socket = max(ellipsoid(eye, vec3(0.20, 0.15, 0.13)), brow - 0.02);
    float grin = 0.055 + 0.03 * roar;
    vec3 maw = q - vec3(0.0, -0.185 + 0.55 * q.x * q.x, 0.20);
    float mouth = ellipsoid(maw, vec3(0.33, grin, 0.20));
    vec2 body = vec2(carve(carve(left, socket, 0.02), mouth, 0.02), HIDE);
    body = nearer(body, vec2(carve(carve(right, socket, 0.02), mouth, 0.02), SHADED));
    body = nearer(body, vec2(horn(q, vec3(0.46, 0.16, 0.00), vec3(1.05, 0.26, -0.05), vec3(1.40, 0.90, 0.12), vec3(0.78, 1.26, 0.22), 0.15), HORN));
    float fork = tail(p, vec3(0.16, -0.60, -0.12), vec3(0.70, -1.30, -0.12), vec3(1.55, -0.80, -0.12), vec3(1.15, 0.00, -0.12));
    vec2 barb = p.xy - vec2(1.17, 0.02);
    fork = min(fork, max(wedge(barb, vec2(0.02, 0.26), vec2(0.17, -0.06), vec2(-0.15, -0.02)), abs(p.z + 0.12) - 0.05));
    body = nearer(body, vec2(fork, TAIL));
    vec3 iris = eye - vec3(gaze.x * sign(p.x) * 0.05, -0.02 + gaze.y * 0.02, -0.06);
    float slit = max(ellipsoid(iris, vec3(0.13, 0.10, 0.07)), brow + 0.015);
    body = nearer(body, vec2(slit, waking > 0.05 ? FIRE : HIDE));
    float comb = abs(mod(q.x, 0.11) - 0.055) * 0.9 + abs(maw.y - grin * 0.55) - 0.045;
    return nearer(body, vec2(max(max(comb, mouth - 0.01), abs(p.z - 0.15) - 0.02), BONE));
}

vec2 map(vec3 p) {
    return guise < 0.5 ? skull(p) : bolt(p);
}

vec3 facing(vec3 p) {
    vec2 step_ = vec2(0.004, 0.0);
    return normalize(vec3(map(p + step_.xyy).x - map(p - step_.xyy).x,
                          map(p + step_.yxy).x - map(p - step_.yxy).x,
                          map(p + step_.yyx).x - map(p - step_.yyx).x));
}

vec3 turned(vec3 p) {
    float yaw = gaze.x * 0.42;
    float nod = gaze.y * 0.18 - 0.06;
    p.xz = mat2(cos(yaw), sin(yaw), -sin(yaw), cos(yaw)) * p.xz;
    p.yz = mat2(cos(nod), sin(nod), -sin(nod), cos(nod)) * p.yz;
    return p;
}

float crown(vec2 p) {
    float rise = beat * 0.16;
    float lick = noise(vec2(p.x * 3.4, p.y * 2.0 - rise)) * 0.6 + noise(vec2(p.x * 7.0, p.y * 4.2 - rise * 1.7)) * 0.4;
    float spread = 1.0 - p.x * p.x * (guise < 0.5 ? 1.5 : 1.9);
    return lick * 1.5 + spread * 0.6 - 0.8 + fury * 0.2 - max(0.0, p.y - 0.6) / (0.6 + fury * 0.8) - max(0.0, 0.2 - p.y) * 2.4;
}

void main() {
    vec2 cell = floor(qt_TexCoord0 * extent);
    vec2 p = (cell + 0.5 - centre) / girth;
    p.y = -p.y;
    fragColor = vec4(0.0);
    if (abs(p.x) > 1.7 || p.y > 2.3 || p.y < -1.5)
        return;
    vec3 spot = vec3(p, 2.0);
    vec2 near = vec2(FAR);
    float brush = FAR;
    for (int step_ = 0; step_ < 64; step_++) {
        near = map(turned(spot));
        if (near.x < 0.004 || spot.z < -1.4)
            break;
        brush = min(brush, near.x);
        spot.z -= near.x * 0.8;
    }
    if (near.x < 0.012) {
        vec3 place = turned(spot);
        if (near.y == FIRE) {
            float flicker = 0.82 + 0.18 * sin(beat * 0.5 + place.x * 9.0) + 0.1 * noise(place.xy * 14.0 + beat * 0.2);
            fragColor = vec4(ramp(0.86 * flicker + 0.12 * waking, cell), 1.0) * qt_Opacity;
            return;
        }
        vec3 normal = facing(place);
        float hearth = max(0.0, dot(normal, normalize(vec3(0.15 * sin(beat * 0.07), -0.62, 0.72))));
        float moon = max(0.0, dot(normal, normalize(vec3(-0.55, 0.75, 0.35))));
        float rim = pow(1.0 - max(0.0, normal.z), 3.0);
        vec2 aside = vec2(abs(place.x) - 0.26, place.y + 0.01);
        float leak = waking * 0.12 * exp(-dot(aside, aside) * 40.0);
        float hide = near.y == HORN ? 0.95 : near.y == BONE ? 1.5 : near.y == SHADED ? 0.72 : guise > 0.5 ? 1.12 : 0.86;
        float light = hide * (hearth * 0.72 + moon * 0.2) * (0.85 + 0.15 * sin(beat * 0.19)) + rim * 0.42 + leak + 0.03;
        float hollow = near.y == TAIL ? 1.0 : guise < 0.5 ? max(smoothstep(0.30, 0.56, place.z), smoothstep(0.012, 0.05, dot(aside, aside))) : smoothstep(-0.02, 0.18, place.z);
        light *= mix(0.3, 1.0, hollow);
        fragColor = vec4(ramp(light * (0.75 + fury * 0.35), cell), 1.0) * qt_Opacity;
        return;
    }
    if (brush < 1.6 / girth) {
        fragColor = vec4(pitch.rgb, 1.0) * qt_Opacity;
        return;
    }
    float blaze = crown(p);
    if (fury > 0.02 && blaze > 0.12 + bayer(cell) * 0.12)
        fragColor = vec4(ramp(0.25 + blaze * (0.55 + fury * 0.5), cell), 1.0) * qt_Opacity;
}
