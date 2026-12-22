import QtQuick
import qs.modules.kit.core

BarWorld {
    id: root
    antialiasing: true
    smooth: true
    onDrawn: context => {
        for (let index = 0; index < 34; index++) {
            const ember = drop(index, 0.9);
            const sway = Math.sin(time * 0.06 + index) * 5;
            const radius = 1.2 + ember.grain * 3.2;
            context.fillStyle = Qt.alpha(Style.skin.glow, 0.25 + 0.6 * scatter(index + 80));
            context.beginPath();
            context.arc(ember.x * pixelSize + sway, height - ember.y * pixelSize, radius, 0, Math.PI * 2);
            context.fill();
        }
    }
}
