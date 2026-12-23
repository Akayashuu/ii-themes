import QtQuick
import qs.modules.kit.core
import qs.modules.kit.outfit
import qs.modules.kit.wallpaper

Item {
    id: root
    default property alias actions: tray.data
    property bool tall: false
    property string lead: ""
    property string title: ""
    property string note: ""
    readonly property int clearing: Style.panoramic ? Style.skin.clearing : 160
    readonly property int margin: 28

    implicitHeight: tall ? clearing : 112
    clip: true

    Behavior on implicitHeight {
        enabled: Style.animated
        NumberAnimation {
            duration: 200
            easing.type: Easing.OutCubic
        }
    }

    Panorama {
        y: Math.min(0, root.height - root.clearing)
        width: parent.width
        height: 860
        radius: 0
        vitals: Climate.vitals
        relief: Climate.relief
        module: "sidebar"

        Loader {
            y: root.clearing - height
            width: parent.width
            height: 90
            active: !Style.panoramic
            sourceComponent: KitScene {
                module: "sidebar"
                vitals: Climate.vitals
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop {
                position: 0
                color: Outfit.base
            }
            GradientStop {
                position: root.tall ? 0.28 : 0.4
                color: Qt.alpha(Outfit.base, 0.94)
            }
            GradientStop {
                position: root.tall ? 0.5 : 0.66
                color: Qt.alpha(Outfit.base, 0)
            }
        }
    }
    Rectangle {
        visible: !root.tall
        width: parent.width
        height: parent.height * 0.6
        gradient: Gradient {
            GradientStop {
                position: 0
                color: Outfit.base
            }
            GradientStop {
                position: 1
                color: Qt.alpha(Outfit.base, 0)
            }
        }
    }
    Rectangle {
        anchors.bottom: parent.bottom
        width: parent.width
        height: 1
        color: Outfit.shade(0.17)
    }

    Column {
        x: root.margin
        anchors.verticalCenter: parent.verticalCenter
        width: Math.min(parent.width * 0.6, 560)
        spacing: 4

        KitLabel {
            visible: root.tall
            width: parent.width
            color: Style.noteInk
            text: root.lead
        }
        KitLabel {
            width: parent.width
            elide: Text.ElideRight
            font.pixelSize: root.tall ? 44 : 32
            font.weight: Font.Bold
            color: Style.skin.ink
            text: root.title
        }
        KitLabel {
            visible: root.note !== ""
            width: parent.width
            wrapMode: Text.Wrap
            color: Style.noteInk
            text: root.note
        }
        Item {
            visible: root.tall
            width: 1
            height: 8
        }
        Row {
            id: tray
            visible: root.tall
            spacing: 8
        }
    }
}
