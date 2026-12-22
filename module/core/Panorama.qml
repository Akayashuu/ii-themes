import QtQuick
import Quickshell.Widgets

ClippingRectangle {
    id: root
    default property alias content: front.data
    required property var vitals
    property var relief: [vitals.level]
    property string module: ""
    readonly property alias backdrop: scenery
    readonly property var land: scenery.land

    radius: 14
    color: Style.card

    function surfaceAt(x) {
        return land?.surfaceAt(x) ?? 147;
    }

    Backdrop {
        id: scenery
        anchors.fill: parent
        vitals: root.vitals
        relief: root.relief
        module: root.module
    }

    Item {
        id: front
        anchors.fill: parent
    }
}
