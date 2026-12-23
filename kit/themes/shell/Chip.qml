import QtQuick
import qs.modules.kit.core

Rectangle {
    id: chip
    property string label
    property string figure
    property color dot: Style.accent
    property color ink: Style.text
    height: 44
    radius: 14
    color: Style.band

    Rectangle {
        x: 10
        y: 11
        width: 7
        height: 7
        radius: 4
        color: chip.dot
    }
    KitLabel {
        x: 22
        y: 6
        width: parent.width - 28
        elide: Text.ElideRight
        font.pixelSize: 12
        color: Style.muted
        text: chip.label
    }
    KitLabel {
        x: 10
        y: 22
        width: parent.width - 16
        elide: Text.ElideRight
        font.pixelSize: 13
        color: chip.ink
        text: chip.figure
    }
}
