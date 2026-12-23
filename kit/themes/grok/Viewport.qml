import QtQuick
import qs.modules.kit.core

Item {
    id: root
    required property int place
    required property bool held
    required property bool worn
    readonly property alias opening: opening
    readonly property color beam: held || worn ? Style.skin.glow : Style.skin.edge
    property real lock: held ? 1 : 0

    Behavior on lock {
        enabled: Style.animated
        NumberAnimation {
            duration: 160
            easing.type: Easing.OutCubic
        }
    }

    Item {
        id: opening
        x: 6
        y: 16
        width: parent.width - 12
        height: parent.height - 22
        opacity: root.held || root.worn ? 1 : 0.62
    }

    PixelText {
        x: 6
        pixelSize: 1
        color: root.held || root.worn ? Style.skin.ink : Style.skin.dim
        text: `${Lang.tr("SECTOR")} ${String(root.place + 1).padStart(3, "0")}`
    }
    PixelText {
        anchors.right: parent.right
        anchors.rightMargin: 6
        visible: root.held || root.worn
        pixelSize: 1
        color: Style.skin.ink
        text: root.worn ? Lang.tr("IN ORBIT") : Lang.tr("LOCKED ON")
    }

    Reticle {
        readonly property real slack: 6 * (1 - root.lock)
        x: slack
        y: 10 + slack
        width: parent.width - slack * 2
        height: parent.height - y - slack
        color: root.beam
    }

    Rectangle {
        readonly property real scan: opening.height * root.lock
        visible: root.held && Style.animated && root.lock < 1
        x: opening.x
        y: opening.y + scan
        width: opening.width
        height: 2
        color: Style.skin.glow
    }
}
