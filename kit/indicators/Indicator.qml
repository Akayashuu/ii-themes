import QtQuick
import qs.modules.kit.core

Item {
    id: root
    required property real value
    required property string icon
    required property string name
    property real from: 0
    property real to: 1
    readonly property real ratio: Math.max(0, Math.min(1, (value - from) / Math.max(0.001, to - from)))
    readonly property bool silent: value <= 0 || icon.endsWith("_off")
    readonly property var skin: Style.skin
    property real shown: ratio
    readonly property var vitals: ({
        awake: !silent,
        asleep: silent,
        level: silent ? 0 : shown,
        agitation: silent ? 0 : shown,
        stormy: value > 1
    })

    implicitWidth: 310
    implicitHeight: panel.implicitHeight + 20

    Behavior on shown {
        enabled: Style.animated
        NumberAnimation {
            duration: 180
            easing.type: Easing.OutCubic
        }
    }

    Plate {
        id: panel
        x: 10
        y: 10
        width: parent.width - 20

        KitScene {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 270
            height: 78
            module: "indicators"
            vitals: root.vitals
        }

        Item {
            width: parent.width
            height: 26

            KitIcon {
                id: mark
                anchors.verticalCenter: parent.verticalCenter
                name: root.icon
                iconSize: 22
                lively: false
                color: root.silent ? root.skin.dim : root.skin.glow
            }
            KitLabel {
                anchors.left: mark.right
                anchors.leftMargin: 10
                anchors.right: figure.left
                anchors.verticalCenter: parent.verticalCenter
                elide: Text.ElideRight
                font.pixelSize: 14
                font.weight: Font.Bold
                color: root.skin.ink
                text: root.name
            }
            PixelText {
                id: figure
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                pixelSize: 3
                color: root.vitals.stormy ? Style.alert : root.silent ? root.skin.dim : root.skin.glow
                text: `${Math.round(root.value * 100)}`
            }
        }

        Meter {
            width: parent.width
            ink: root.vitals.stormy ? Style.alert : root.skin.glow
            ratio: root.silent ? 0 : root.shown
        }
    }
}
