import QtQuick

Canvas {
    width: 18
    height: 18
    onPaint: {
        const context = getContext("2d");
        context.reset();
        context.strokeStyle = "#ffffff";
        context.lineWidth = 1.5;
        context.translate(width / 2, height / 2);
        for (let petal = 0; petal < 6; petal++) {
            context.rotate(Math.PI / 3);
            context.beginPath();
            context.ellipse(-2.6, -8, 5.2, 9);
            context.stroke();
        }
    }
}
