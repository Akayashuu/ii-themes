import QtQuick
import qs.modules.kit.core

Item {
    id: root
    required property rect region
    required property point aim
    required property color shadow
    property bool taken: false
    property bool aimed: false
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
        width: Math.round(root.region.width)
        height: Math.round(root.region.height)
        name: "capture.frame"
        given: ({ size: Qt.size(width, height), taken: root.taken })
        fallback: Component {
            CaptureFrame {}
        }
    }

    CaptureTag {
        readonly property real below: root.region.y + root.region.height + 14
        visible: root.framing && !root.taken
        x: Math.max(8, Math.min(root.width - width - 8, root.region.x + root.region.width - width))
        y: below + height > root.height ? root.region.y + root.region.height - height - 14 : below
        text: `${Math.round(root.region.width)} x ${Math.round(root.region.height)}`
    }
}
