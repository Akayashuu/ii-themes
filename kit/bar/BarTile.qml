import QtQuick
import qs.modules.kit.core

Rectangle {
    property real from: 0
    property real to: 0
    readonly property int inset: 3

    x: Style.vertical ? inset : from
    y: Style.vertical ? from : inset
    width: Style.vertical ? parent.width - inset * 2 : to - from
    height: Style.vertical ? to - from : parent.height - inset * 2
    visible: to - from > radius * 2
    radius: Math.min(Style.theme.bar.radius, Math.min(width, height) / 2)
}
