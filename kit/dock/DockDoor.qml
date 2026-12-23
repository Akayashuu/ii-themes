import QtQuick
import Quickshell
import Quickshell.Wayland
import qs
import qs.modules.common

Scope {
    id: root
    readonly property var options: Config.options.dock
    property bool pinned: options.pinnedOnStartup

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: quay
            required property var modelData
            readonly property int gap: Appearance.sizes.hyprlandGapsOut
            readonly property bool raised: root.pinned || shelf.wanted || root.options.hoverToReveal && hover.containsMouse || !ToplevelManager.activeToplevel?.activated
            readonly property int threshold: root.options.hoverToReveal ? root.options.hoverRegionHeight : -1

            screen: modelData
            visible: !GlobalStates.screenLocked
            color: "transparent"
            implicitHeight: shelf.implicitHeight + gap * 2
            exclusiveZone: root.pinned ? implicitHeight - gap : 0
            WlrLayershell.namespace: "quickshell:dock"
            mask: Region {
                item: hover
            }

            anchors {
                bottom: true
                left: true
                right: true
            }

            MouseArea {
                id: hover
                anchors.horizontalCenter: parent.horizontalCenter
                y: quay.raised ? 0 : quay.height - quay.threshold
                width: shelf.implicitWidth + quay.gap * 2
                height: parent.height
                hoverEnabled: true

                Behavior on y {
                    animation: Appearance.animation.elementMoveFast.numberAnimation.createObject(this)
                }

                DockShelf {
                    id: shelf
                    x: quay.gap
                    y: quay.gap
                    pinned: root.pinned
                    onPinRequested: root.pinned = !root.pinned
                }
            }
        }
    }
}
