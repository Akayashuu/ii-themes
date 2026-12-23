import QtQuick

Ribbon {
    property real swell: height / 96
    readonly property real calm: world.asleep ? 1 : 0

    visible: world.concealed < y + height
    inks: [1, 2, 3, 4].map(shade => Tones.blend(Style.card, world.tint, shade * 0.17)).concat([1, 2, 3, 4].map(shade => Tones.blend(Style.card, world.awake && !world.stormy ? "#9a6bff" : world.tint, shade * 0.17)))
    fragmentShader: Qt.resolvedUrl("../shaders/aurora.frag.qsb")
}
