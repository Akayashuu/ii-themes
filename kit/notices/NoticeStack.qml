import QtQuick
import Quickshell
import qs.modules.kit.core

Flickable {
    id: root
    contentHeight: pile.implicitHeight
    interactive: contentHeight > height

    Column {
        id: pile
        width: root.width
        spacing: Style.skin.gap

        add: Transition {
            enabled: Style.animated

            NumberAnimation {
                property: "x"
                from: root.width + 20
                to: 0
                duration: 320
                easing.type: Easing.OutBack
                easing.overshoot: 0.8
            }
        }
        move: Transition {
            enabled: Style.animated

            NumberAnimation {
                property: "y"
                duration: 200
                easing.type: Easing.OutCubic
            }
        }

        Repeater {
            model: ScriptModel {
                values: Notices.waiting
            }
            delegate: NoticeCard {
                width: pile.width
            }
        }
    }
}
