import QtQuick
import qs.modules.kit.core

PixelSprite {
    id: root
    property real age: Clock.moonAge
    pixelSize: 2
    color: Style.skin.glow
    highlight: Qt.alpha(Style.skin.dim, 0.35)
    frames: [disk(age)]

    function disk(age) {
        const middle = 4;
        const terminator = Math.cos(age * 2 * Math.PI);
        return Array.from({ length: 9 }, (unusedRow, y) => {
            const reach = Math.sqrt(18 - (y - middle) * (y - middle));
            return Array.from({ length: 9 }, (unusedColumn, x) => {
                const offset = x - middle;
                if (Math.abs(offset) > reach)
                    return ".";
                return (age < 0.5 ? offset > terminator * reach : offset < -terminator * reach) ? "#" : "o";
            }).join("");
        });
    }
}
