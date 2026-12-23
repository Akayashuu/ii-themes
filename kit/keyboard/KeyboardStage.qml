import QtQuick
import qs.modules.kit.core

Item {
    id: root
    property bool pinned: false
    property real excitement: 0
    property real shore: 0
    readonly property string form: Style.panelForm
    readonly property bool moored: form === "strip"
    readonly property string title: Style.skin.word("keyboard", Lang.tr("Keyboard"))
    readonly property var vitals: ({ awake: true, asleep: false, level: 0.4 + excitement * 0.6, agitation: excitement, stormy: false })
    readonly property var hem: ({
        islands: { left: 84, top: 16, right: 16, bottom: 16 },
        capsule: { left: 16, top: 84, right: 16, bottom: 18 },
        strip: { left: 80, top: 20, right: 80, bottom: 16 }
    })[form] ?? { left: 184, top: 14, right: 14, bottom: 14 }

    signal pinToggled()
    signal closed()

    implicitWidth: moored ? shore : pad.implicitWidth + hem.left + hem.right
    implicitHeight: pad.implicitHeight + hem.top + hem.bottom

    KeyboardGround {
        anchors.fill: parent
        stage: root
    }
    KeyPad {
        id: pad
        x: Math.round((root.width - root.hem.left - root.hem.right - width) / 2) + root.hem.left
        y: root.hem.top
        width: implicitWidth
        height: implicitHeight
        onStruck: settling.restart()
    }

    NumberAnimation {
        id: settling
        target: root
        property: "excitement"
        from: 1
        to: 0
        duration: 1800
    }
}
