import QtQuick

Item {
    id: root
    required property var blaze
    property int grain: 3
    property real beat: 0
    property real travel: beat
    property real shore: height * 0.7
    property real hearth: width / 2
    property real heat: 0.5

    Molten {
        readonly property real travel: root.travel
        readonly property real shore: Math.round(root.shore / grain)
        readonly property real hearth: root.hearth / grain
        readonly property real heat: root.heat
        blaze: root.blaze
        grain: root.grain
        beat: root.beat
        fragmentShader: Qt.resolvedUrl("../shaders/inferno.frag.qsb")
    }
}
