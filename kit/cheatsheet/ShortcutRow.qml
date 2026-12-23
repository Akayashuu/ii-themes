import QtQuick
import qs.modules.kit.controls
import qs.modules.kit.core

MouseArea {
    id: root
    required property var shortcut
    property bool lit: false

    implicitHeight: 40
    hoverEnabled: true

    Slab {
        anchors.fill: parent
        anchors.margins: 2
        visible: root.lit
        raised: false
        color: Tones.blend(Style.barGround, Style.skin.glow, 0.2)
    }

    Row {
        id: caps
        x: 10
        anchors.verticalCenter: parent.verticalCenter
        spacing: 4

        Repeater {
            model: root.shortcut.caps
            delegate: KeyCap {
                required property string modelData
                lit: root.lit
                text: modelData
            }
        }
    }
    KitLabel {
        x: caps.x + Math.max(150, caps.width) + 12
        width: parent.width - x - 10
        anchors.verticalCenter: parent.verticalCenter
        elide: Text.ElideRight
        font.pixelSize: 13
        color: Style.skin.ink
        text: root.shortcut.text
    }
}
