import QtQuick
import qs.modules.kit.core

PixelScene {
    id: root
    property string game: "pong"
    property color tint: Style.skin.glow
    readonly property var hues: ["#ff5f6d", "#f5d547", "#62d66b", "#4fd8f0", "#b36bff", "#ff9f43"]
    readonly property var invader: [["..#...#..", ".#######.", "##.###.##", "#########", "#.#...#.#"], ["#.#...#.#", "#########", "##.###.##", ".#######.", "..#...#.."]]

    vitals: ({ name: "", awake: true, asleep: false, stormy: false, level: 0, agitation: 0 })
    pixelSize: 5
    onDrawn: context => {
        paintBlock(context, 0, 0, columns + 1, rows + 1, "#08090c");
        switch (game) {
        case "pong":
            return playPong(context);
        case "dvd":
            return playDvd(context);
        case "snake":
            return playSnake(context);
        case "invaders":
            return playInvaders(context);
        case "tetris":
            return playTetris(context);
        }
    }

    function playPong(context) {
        const across = bounce(time * 1.6, columns - 9) + 4;
        const down = bounce(time * 1.1, rows - 2);
        for (let y = 1; y < rows; y += 4)
            paintBlock(context, columns / 2, y, 1, 2, "#5a5a5a");
        paintBlock(context, 2, Math.max(0, Math.min(rows - 10, down - 4)), 2, 10, tint);
        paintBlock(context, columns - 4, Math.max(0, Math.min(rows - 10, down - 6)), 2, 10, tint);
        paintBlock(context, across, down, 2, 2, "#ffffff");
    }

    function playDvd(context) {
        const spanX = columns - 23;
        const spanY = rows - 11;
        const hits = Math.floor(time / spanX) + Math.floor(time * 0.7 / spanY);
        const ink = hues[wrap(hits, hues.length)];
        const logo = ["#####..#...#.#####..", ".#..##.#...#..#..##.", ".#...#..#.#...#...#.", ".#..##..#.#...#..##.", "#####....#...#####..", "....................", "..################..", "######.......#######", "..################.."];
        paintSprite(context, logo, Math.round(bounce(time, spanX)) + 1, Math.round(bounce(time * 0.7, spanY)) + 1, { "#": ink }, ink);
    }

    function playSnake(context) {
        const lanes = Math.max(1, Math.floor((rows - 6) / 8));
        const lap = columns - 8;
        const place = step => {
            const along = wrap(step, lanes * (lap + 8));
            const lane = Math.floor(along / (lap + 8));
            const run = along - lane * (lap + 8);
            const forth = lane % 2 === 0;
            const x = Math.min(run, lap);
            return [4 + (forth ? x : lap - x), 3 + lane * 8 + Math.max(0, run - lap)];
        };
        const meal = place(Math.ceil((time + 20) / 40) * 40);
        paintBlock(context, meal[0], meal[1], 2, 2, "#ff5f6d");
        for (let index = 0; index < 22; index++) {
            const [x, y] = place(time - index);
            paintBlock(context, x, y, 2, 2, index ? tint : "#ffffff");
        }
    }

    function playInvaders(context) {
        const march = Math.floor(time / 5);
        const shift = Math.round(bounce(march * 2, 12));
        for (let line = 0; line < 3; line++) {
            for (let seat = 0; seat < Math.floor((columns - 16) / 13); seat++)
                paintSprite(context, invader[(march + line) % 2], 2 + shift + seat * 13, 3 + line * 8, { "#": hues[line + 2] }, hues[line + 2]);
        }
        const ship = Math.round(bounce(time * 0.9, columns - 10));
        paintBlock(context, ship, rows - 4, 9, 2, tint);
        paintBlock(context, ship + 4, rows - 6, 1, 2, tint);
        paintBlock(context, ship + 4, rows - 7 - time * 3 % rows, 1, 3, "#ffffff");
    }

    function playTetris(context) {
        const wide = Math.floor(columns / 4);
        const tall = Math.floor(rows / 4);
        const brick = (x, y, ink) => paintBlock(context, x * 4, y * 4, 3, 3, ink);
        const pile = Array.from({ length: wide }, (unused, x) => 2 + Math.floor(scatter(x * 0.5 | 0) * tall * 0.45));
        pile.forEach((height, x) => {
            for (let y = 0; y < height; y++)
                brick(x, tall - 1 - y, hues[Math.floor(scatter((x >> 1) + y * 7) * hues.length)]);
        });
        const round = Math.floor(time / (tall * 2));
        const seat = Math.floor(scatter(round) * (wide - 3));
        const shape = [[[0, 0], [1, 0], [0, 1], [1, 1]], [[0, 0], [1, 0], [2, 0], [1, 1]], [[0, 0], [0, 1], [1, 1], [2, 1]], [[0, 0], [1, 0], [1, 1], [2, 1]]][round % 4];
        const fallen = Math.floor(time / 2) % tall;
        shape.forEach(([x, y]) => {
            if (fallen + y < tall - pile[seat + x])
                brick(seat + x, fallen + y, hues[round % hues.length]);
        });
    }
}
