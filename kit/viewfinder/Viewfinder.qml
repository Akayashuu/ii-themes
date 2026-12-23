import QtQuick
import qs.modules.kit.core

Item {
    id: root
    required property rect region
    required property point aim
    required property color shadow
    property bool taken: false
    property bool aimed: false
    readonly property int margin: Style.panelForm === "strip" ? 0 : 8
    readonly property size extent: Qt.size(Math.round(region.width), Math.round(region.height))
    readonly property bool framing: region.width > 0 && region.height > 0

    Rectangle {
        visible: !root.taken
        x: root.region.x - border.width
        y: root.region.y - border.width
        width: root.region.width + border.width * 2
        height: root.region.height + border.width * 2
        color: "transparent"
        border.width: Math.max(root.width, root.height)
        border.color: root.shadow
    }

    Rectangle {
        visible: root.aimed && !root.taken
        x: root.aim.x
        width: 1
        height: parent.height
        color: Qt.alpha(Style.skin.glow, 0.3)
    }
    Rectangle {
        visible: root.aimed && !root.taken
        y: root.aim.y
        width: parent.width
        height: 1
        color: Qt.alpha(Style.skin.glow, 0.3)
    }

    Slot {
        visible: root.framing
        x: Math.round(root.region.x)
        y: Math.round(root.region.y)
        width: root.extent.width
        height: root.extent.height
        shaped: true
        name: "capture.frame"
        given: ({ size: root.extent, taken: root.taken })
        fallback: Component {
            CaptureFrame {}
        }
    }

    Loader {
        readonly property int gap: Style.panelForm === "strip" ? 3 : 14
        readonly property real below: root.region.y + root.region.height + gap
        active: root.framing && !root.taken
        x: Math.max(root.margin, Math.min(root.width - width - root.margin, root.region.x + root.region.width - width))
        y: below + height > root.height ? root.region.y + root.region.height - height - gap : below
        sourceComponent: Style.panelForm === "capsule" ? score : tag
    }

    Component {
        id: tag
        CaptureTag {
            readonly property bool railed: Style.panelForm === "strip"
            lit: railed
            rounding: railed ? 0 : Style.skin.radius || Style.radius
            text: `${root.extent.width} x ${root.extent.height}`
        }
    }
    Component {
        id: score
        CaptureScore {
            size: root.extent
        }
    }
}
