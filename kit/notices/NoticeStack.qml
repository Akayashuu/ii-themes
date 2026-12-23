import QtQuick
import Quickshell
import qs
import qs.modules.common
import qs.modules.kit.core

Flickable {
    id: root
    readonly property string form: Style.panelForm
    readonly property bool central: form === "islands"
    contentHeight: pile.implicitHeight
    readonly property bool yielding: central && GlobalStates.osdVolumeOpen && !Config.options.bar.bottom
    topMargin: form === "capsule" ? Math.max(0, height - contentHeight) : yielding ? 62 : 0
    onTopMarginChanged: returnToBounds()
    interactive: contentHeight > height

    Column {
        id: pile
        width: root.width
        spacing: root.form === "strip" ? 2 : Math.max(8, Style.skin.gap)

        add: Transition {
            enabled: Style.animated

            NumberAnimation {
                property: root.central ? "scale" : "x"
                from: root.central ? 0.6 : root.width + 20
                to: root.central ? 1 : 0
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
            NumberAnimation {
                property: "scale"
                to: 1
                duration: 200
            }
            NumberAnimation {
                property: "x"
                to: 0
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
