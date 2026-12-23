import QtQuick
import qs.modules.kit.core

Row {
    property string host
    property string command
    KitLabel {
        color: Style.accent
        text: `root@${host}`
    }
    KitLabel {
        color: Style.muted
        text: ":~# "
    }
    KitLabel {
        text: command
    }
}
