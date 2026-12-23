import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.SystemTray
import qs.modules.ii.bar
import qs.modules.kit.core
import qs.services

Column {
    id: root
    property bool unfolded: false
    property var menu: null
    readonly property list<var> hidden: TrayService.unpinnedItems
    readonly property list<var> pinned: TrayService.pinnedItems

    spacing: 4
    visible: hidden.length + pinned.length > 0

    function present(window) {
        if (menu !== window)
            menu?.close();
        menu = window;
        grab.active = true;
    }

    HyprlandFocusGrab {
        id: grab
        windows: [root.QsWindow.window, root.menu]
        onCleared: {
            root.menu?.close();
            root.menu = null;
        }
    }

    Grid {
        anchors.horizontalCenter: parent.horizontalCenter
        columns: 2
        spacing: 6

        Repeater {
            model: ScriptModel {
                values: root.unfolded ? [...root.hidden, ...root.pinned] : [...root.pinned]
            }
            delegate: SysTrayItem {
                required property SystemTrayItem modelData
                width: 22
                height: 22
                item: modelData
                onMenuOpened: window => root.present(window)
                onMenuClosed: grab.active = false
                layer.enabled: true
                layer.effect: MultiEffect {
                    shadowEnabled: true
                    shadowColor: Style.skin.ink
                    shadowBlur: 0.25
                    shadowOpacity: 0.9
                    shadowHorizontalOffset: 0
                    shadowVerticalOffset: 0
                }
            }
        }
    }

    BarButton {
        width: parent.width
        height: 20
        visible: root.hidden.length > 0
        icon: root.unfolded ? "keyboard_arrow_down" : "keyboard_arrow_up"
        ink: Style.barSoft
        onClicked: root.unfolded = !root.unfolded
    }
}
