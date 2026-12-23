import QtQuick
import qs.modules.kit.core

Item {
    id: root
    default property Item piece
    property int padding: 7
    property bool wanted: true
    readonly property bool vertical: Style.vertical
    readonly property int inset: 4
    readonly property real span: vertical ? piece?.implicitHeight ?? 0 : piece?.implicitWidth ?? 0

    width: vertical ? parent?.width ?? 0 : span
    height: vertical ? implicitHeight : parent?.height ?? 0
    implicitHeight: span > 0 ? span + padding * 2 : 0
    visible: wanted && span > 0
    children: [piece]

    Binding {
        when: root.vertical
        target: root.piece
        property: "width"
        value: root.width - root.inset * 2
    }
    Binding {
        target: root.piece
        property: "x"
        value: root.vertical ? root.inset : 0
    }
    Binding {
        target: root.piece
        property: "y"
        value: root.vertical ? root.padding : Math.round((root.height - root.piece.height) / 2)
    }
}
