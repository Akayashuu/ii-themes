import QtQuick
import qs.modules.kit.core

Row {
    property int beat: 0
    property bool broken: false
    property string verb
    property string aside
    readonly property color ink: broken ? Style.alert : Style.accent
    spacing: 7
    KitLabel {
        width: 9
        color: ink
        text: broken ? "✗" : Style.theme.spinner[Math.floor(beat / 2) % Style.theme.spinner.length]
    }
    KitLabel {
        color: ink
        text: verb
    }
    KitLabel {
        color: Style.muted
        text: aside
    }
}
