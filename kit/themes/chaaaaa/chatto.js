.pragma library

const coats = {
    orange: ["#8f2413", "#c93f0c", "#ee5f0e", "#ff7d22", "#ff9a42", "#ffbd6e", "#ffdc9c"],
    purple: ["#3f2491", "#6440c4", "#7f58e6", "#9a78fa", "#b497ff", "#cfbaff", "#e9dcff"],
    blue: ["#153f94", "#1f62cc", "#2f83ee", "#4ea0ff", "#7abaff", "#a6d3ff", "#d3eaff"],
    green: ["#0d5a5c", "#14857a", "#1fab90", "#38c9a6", "#66debe", "#98eed4", "#cbf9e8"],
    pink: ["#8c1f5f", "#c93b80", "#ee5b9c", "#ff80b4", "#ffa2c9", "#ffc4dc", "#ffe2ee"],
    yellow: ["#9a4b0a", "#d27c0a", "#f2a516", "#ffc331", "#ffd65f", "#ffe58e", "#fff3c2"],
    white: ["#8077a3", "#b0a6cc", "#d3cbe4", "#ebe4f2", "#f8f3f8", "#ffffff", "#ffffff"]
};
const bayer = [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5];
const night = "#1c1210";
const groomed = {};
const CHIN = 0.52;

function scatter(seed) {
    const wave = Math.sin(seed * 127.1 + 311.7) * 43758.5453;
    return wave - Math.floor(wave);
}

function dither(x, y) {
    return (bayer[(y & 3) * 4 + (x & 3)] + 0.5) / 16;
}

function segment(x, y, fromX, fromY, toX, toY) {
    const alongX = toX - fromX, alongY = toY - fromY;
    const share = Math.max(0, Math.min(1, ((x - fromX) * alongX + (y - fromY) * alongY) / (alongX * alongX + alongY * alongY)));
    return Math.hypot(x - fromX - alongX * share, y - fromY - alongY * share);
}

function triangle(x, y, a, b, c) {
    const side = (p, q) => (q[0] - p[0]) * (y - p[1]) - (q[1] - p[1]) * (x - p[0]);
    const first = side(a, b), second = side(b, c), third = side(c, a);
    if ((first >= 0 && second >= 0 && third >= 0) || (first <= 0 && second <= 0 && third <= 0))
        return 0;
    return Math.min(segment(x, y, a[0], a[1], b[0], b[1]), segment(x, y, b[0], b[1], c[0], c[1]), segment(x, y, c[0], c[1], a[0], a[1]));
}

function furTone(u, v, column, row, twitch, earsOnly) {
    const lift = (v - 0.62) / (v < 0.62 ? 0.46 : 0.38);
    const spread = u / 0.5;
    const reach = Math.pow(Math.abs(spread), 2.3) + Math.pow(Math.abs(lift), 2.3);
    const strand = scatter(column * 1.7 + Math.floor((row + Math.abs(column) * 0.35) / 3) * 57.3);
    const fuzz = (strand - 0.5) * 0.1;
    if (reach < 1 + fuzz) {
        if (earsOnly)
            return -1;
        const depth = Math.sqrt(Math.max(0, 1 - reach));
        return 0.33 + depth * 0.3 - lift * 0.3 - spread * 0.13 + (strand - 0.5) * 0.2;
    }
    if (v > CHIN)
        return -1;
    const bend = u < 0 ? twitch : 0;
    const gap = triangle(Math.abs(u), v, [0.405, 0.42], [0.315 + bend, 0.09 + bend * 0.6], [0.07, 0.3]);
    if (gap > 0.085 + fuzz * 0.16)
        return -1;
    const crease = Math.min(1, (reach - 1) * 1.5);
    const hollow = Math.max(0, 1 - Math.hypot((Math.abs(u) - 0.3) / 0.1, (v - 0.22) / 0.13));
    return 0.36 + crease * 0.3 + (u < 0 ? 0.07 : -0.05) - hollow * 0.2 + (strand - 0.5) * 0.2;
}

function shadesOf(breadth, height, row, twitch, earsOnly) {
    return Array.from({ length: breadth + 2 }, (unused, index) => {
        const column = index - 1;
        const tone = furTone((column + 0.5) / breadth - 0.5, (row + 0.5) / height, column - breadth / 2, row, twitch, earsOnly);
        return tone < 0 ? -1 : Math.max(0, Math.min(6, Math.floor(tone * 7 + (dither(column + 4, row + 4) - 0.5) * 0.7)));
    });
}

function commonest(shades, from, to) {
    const counts = [0, 0, 0, 0, 0, 0, 0];
    for (let place = from; place < to; place++)
        counts[shades[place]]++;
    return counts.indexOf(Math.max(...counts));
}

function combRow(shades, row, coat, strands) {
    for (let from = 0; from < shades.length; from++) {
        if (shades[from] < 0)
            continue;
        let to = from;
        while (shades[to] >= 0)
            to++;
        const ground = commonest(shades, from, to);
        coat[ground].push(from - 1, row, to - from);
        for (let place = from; place < to; place++) {
            const shade = shades[place], start = place;
            while (place + 1 < to && shades[place + 1] === shade)
                place++;
            if (shade !== ground)
                strands[shade].push(start - 1, row, place + 1 - start);
        }
        from = to;
    }
}

function groom(breadth, height, twitch, earsOnly) {
    const key = `${breadth}:${height}:${twitch}:${earsOnly}`;
    if (groomed[key])
        return groomed[key];
    const layers = [0, 1].map(() => [[], [], [], [], [], [], []]);
    for (let row = -1; row <= height; row++)
        combRow(shadesOf(breadth, height, row, twitch, earsOnly), row, ...layers);
    groomed[key] = layers;
    return layers;
}

function comb(context, unit, layers, inks, left, top) {
    for (const layer of layers) {
        for (let shade = 0; shade < layer.length; shade++) {
            const strokes = layer[shade];
            context.fillStyle = inks[shade];
            for (let place = 0; place < strokes.length; place += 3)
                context.fillRect((left + strokes[place]) * unit, (top + strokes[place + 1]) * unit, strokes[place + 2] * unit, unit);
        }
    }
}

function brush(context, unit) {
    return (x, y, breadth, height, ink) => {
        context.fillStyle = ink;
        context.fillRect(Math.round(x) * unit, Math.round(y) * unit, Math.round(breadth) * unit, Math.round(height) * unit);
    };
}

function stamp(fill, left, top, breadth, height, inkAt) {
    for (let y = Math.floor(top); y < top + height; y++) {
        let start = 0, held = null;
        const last = Math.ceil(left + breadth);
        for (let x = Math.floor(left); x <= last; x++) {
            const ink = x === last ? null : inkAt((x + 0.5 - left) / breadth, (y + 0.5 - top) / height, x, y);
            if (ink === held)
                continue;
            if (held)
                fill(start, y, x - start, 1, held);
            start = x;
            held = ink;
        }
    }
}

function eye(fill, x, y, breadth, mood) {
    const reach = breadth * 0.115;
    const thick = Math.max(0.55, breadth * 0.024);
    if (breadth < 15) {
        const flat = mood === "asleep";
        fill(Math.floor(x) - (flat ? 1 : 0), Math.round(y), flat ? 2 : 1, flat ? 1 : 2, night);
        return;
    }
    if (mood === "asleep") {
        fill(x - reach, y, reach * 2, Math.max(1, thick * 2), night);
        return;
    }
    if (mood === "worried" || mood === "curious") {
        const half = Math.max(1, Math.round(breadth * 0.13) / 2);
        const tall = half > 1 ? half * 3 : 3;
        stamp(fill, Math.round(x - half), Math.round(y - tall / 2), half * 2, Math.round(tall), (u, v) => {
            if (half > 1 && Math.hypot(u - 0.5, v - 0.5) > 0.52)
                return null;
            return breadth > 15 && Math.hypot(u - 0.34, (v - 0.27) * 1.4) < 0.2 ? "#ffffff" : night;
        });
        return;
    }
    const middle = y + reach * 0.55;
    stamp(fill, x - reach * 1.5, middle - reach * 1.5, reach * 3, reach * 2.2, (u, v) => {
        const across = (u - 0.5) * reach * 3, down = (v - 1.5 / 2.2) * reach * 2.2;
        const gap = down < 0 ? Math.abs(Math.hypot(across, down) - reach) : Math.hypot(Math.abs(across) - reach, down);
        return gap < thick + 0.12 ? night : null;
    });
}

function dress(fill, wear, x, top, breadth, height, paintEars) {
    if (wear === "shades" || wear === "glasses") {
        const clear = wear === "glasses";
        const y = top + height * (clear ? 0.43 : 0.5), lens = breadth * (clear ? 0.34 : 0.31), tall = breadth * (clear ? 0.32 : 0.21);
        const frame = wear === "shades" ? "#14121c" : "#7a4a22";
        fill(x - breadth * 0.45, y + tall * (clear ? 0.45 : 0.2), breadth * 0.9, Math.max(1, breadth * 0.03), frame);
        for (const side of [-1, 1])
            stamp(fill, x + side * breadth * 0.185 - lens / 2, y, lens, tall, (u, v) => {
                const round = Math.pow(Math.abs(u * 2 - 1), 3) + Math.pow(Math.abs(v * 2 - 1), 3);
                if (round > 1)
                    return null;
                if (wear === "glasses")
                    return round > 0.5 ? frame : null;
                return Math.abs(u + v * 0.6 - 0.55) < 0.11 ? "#6f7bb8" : v > 0.72 ? "#2c2a44" : frame;
            });
        return;
    }
    if (wear === "straw") {
        stamp(fill, x - breadth * 0.24, top - height * 0.1, breadth * 0.48, height * 0.42, (u, v, px, py) => {
            if (Math.pow(Math.abs(u * 2 - 1), 2.8) + Math.pow(Math.max(0, 1 - v * 1.7), 2.8) > 1)
                return null;
            if (v > 0.58)
                return u < 0.3 ? "#ff8fae" : u > 0.8 ? "#b83a62" : "#e4567f";
            return (px + py) % 3 === 0 ? "#d99a3f" : u < 0.45 ? "#ffdf94" : "#f2bd5e";
        });
        stamp(fill, x - breadth * 0.56, top + height * 0.2, breadth * 1.12, height * 0.17, (u, v, px, py) => {
            if (Math.hypot(u * 2 - 1, v * 2 - 1) > 1)
                return null;
            return v > 0.7 ? "#b87429" : (px + py * 2) % 4 === 0 ? "#d99a3f" : u < 0.45 ? "#ffdf94" : "#f2bd5e";
        });
        return;
    }
    if (wear === "beanie") {
        stamp(fill, x - breadth * 0.41, top + height * 0.03, breadth * 0.82, height * 0.34, (u, v, px) => {
            if (Math.pow(Math.abs(u * 2 - 1), 2.2) + Math.pow(1 - v, 2.2) > 1)
                return null;
            return px % 3 === 0 ? "#cbb797" : u < 0.55 ? "#fff4dc" : "#ead9b9";
        });
        paintEars();
        stamp(fill, x - breadth * 0.46, top + height * 0.29, breadth * 0.92, height * 0.13, (u, v, px) => {
            if (Math.pow(Math.abs(u * 2 - 1), 7) + Math.pow(Math.abs(v * 2 - 1), 3) > 1)
                return null;
            return v > 0.8 ? "#b9a27c" : px % 3 === 0 ? "#dcc7a2" : u < 0.6 ? "#fffaf0" : "#f0e2c6";
        });
        stamp(fill, x - breadth * 0.12, top - height * 0.13, breadth * 0.24, breadth * 0.24, (u, v, px, py) => Math.hypot(u * 2 - 1, v * 2 - 1) > 1 ? null : u + v > 1.35 ? "#dcc7a2" : scatter(px * 3 + py * 7) > 0.75 ? "#efe0c4" : "#ffffff");
        return;
    }
    if (wear === "beret") {
        const slant = breadth * 0.05;
        fill(x - slant, top - height * 0.11, Math.max(1, breadth * 0.05), height * 0.12, "#43217a");
        stamp(fill, x - slant - breadth * 0.31, top - height * 0.04, breadth * 0.62, height * 0.31, (u, v) => {
            const reach = Math.pow(Math.abs(u * 2 - 1), 2.2) + Math.pow(Math.abs(v * 2 - 1), 2.2);
            return reach > 1 ? null : v > 0.8 ? "#43217a" : u + v * 1.4 < 0.8 ? "#a56be6" : u + v > 1.4 ? "#592d97" : "#7a43c0";
        });
    }
}

function paint(context, unit, options) {
    const fill = brush(context, unit);
    const { x, base, breadth, coat, mood = "happy", wear = "", twitch = 0 } = options;
    const inks = coats[coat];
    const broad = Math.round(breadth);
    const height = Math.round(breadth * 0.94);
    const left = Math.round(x - broad / 2), top = Math.round(base - height);
    const brushFur = earsOnly => comb(context, unit, groom(broad, height, twitch, earsOnly), inks, left, top);
    brushFur(false);
    const centre = left + broad / 2;
    if (breadth > 24)
        for (const side of [-1, 1])
            stamp(fill, centre + side * broad * 0.355 - broad * 0.07, top + height * 0.68, broad * 0.14, height * 0.075, (u, v, px, py) => Math.hypot(u * 2 - 1, v * 2 - 1) < 1 && (px + py) % 2 === 0 ? coat === "orange" ? "#ff5a5f" : "#ff7fae" : null);
    if (wear !== "shades")
        for (const side of [-1, 1])
            eye(fill, centre + side * broad * 0.187, top + height * 0.6, broad, mood);
    if (mood === "worried" && breadth > 14)
        fill(centre - broad * 0.03, top + height * 0.72, Math.max(2, broad * 0.06), Math.max(2, broad * 0.06), night);
    if (wear)
        dress(fill, wear, centre, top, broad, height, () => brushFur(true));
}

function girthOf(level) {
    return 62 + Math.min(1, level) * 22;
}

function crownOf(level) {
    return (156 - girthOf(level) * 0.97) * 2;
}
