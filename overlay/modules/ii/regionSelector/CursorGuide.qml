import QtQuick
import qs.modules.kit.core
import qs.modules.kit.viewfinder

Item {
    id: root
    property var action
    property var selectionMode
    readonly property bool dressed: Surfaces.themed("capture")

    implicitWidth: dressed ? tag.x + tag.width : guide.implicitWidth
    implicitHeight: dressed ? tag.y + tag.height : guide.implicitHeight

    UpstreamCursorGuide {
        id: guide
        visible: !root.dressed
        action: root.action
        selectionMode: root.selectionMode
    }

    CaptureTag {
        id: tag
        x: 14
        y: 14
        visible: root.dressed
        lit: true
        icon: guide.materialSymbol
        text: guide.description
        wordy: guide.showDescription
    }
}
