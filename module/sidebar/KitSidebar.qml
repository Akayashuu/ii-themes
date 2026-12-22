import QtQuick
import Quickshell
import Quickshell.Bluetooth
import qs
import qs.services
import qs.modules.common
import qs.modules.ii.sidebarRight
import qs.modules.ii.sidebarRight.quickToggles
import qs.modules.ii.sidebarRight.bluetoothDevices
import qs.modules.ii.sidebarRight.nightLight
import qs.modules.ii.sidebarRight.volumeMixer
import qs.modules.ii.sidebarRight.wifiNetworks
import qs.modules.kit.clock
import qs.modules.kit.core

FocusScope {
    id: root
    property bool editMode: false
    property bool counted: false
    readonly property var skin: Style.skin
    readonly property var sliders: Config.options.sidebar.quickSliders
    readonly property string toggles: Config.options.sidebar.quickToggles.style
    readonly property bool android: toggles === "android"

    focus: true
    Keys.onPressed: event => event.accepted = board.handle(event)
    Component.onCompleted: count(Drawer.open)
    Component.onDestruction: count(false)

    function count(open) {
        if (open === counted)
            return;
        counted = open;
        if (open)
            Style.popupOpened();
        else
            Style.popupClosed();
    }

    Connections {
        target: Drawer
        function onOpenChanged() {
            root.count(Drawer.open);
            if (Drawer.open)
                return;
            for (const dialog of [speakers, microphones, bluetooth, wifi])
                dialog.shown = false;
        }
    }

    Panorama {
        id: world
        anchors.fill: parent
        visible: Drawer.open
        radius: Appearance.rounding.screenRounding - Appearance.sizes.hyprlandGapsOut + 1
        vitals: Drawer.vitals
        relief: Drawer.relief
        module: "sidebar"

        Loader {
            y: 52
            width: parent.width
            active: !Style.panoramic
            height: 90
            sourceComponent: KitScene {
                module: "sidebar"
                vitals: Drawer.vitals
            }
        }

        PixelText {
            x: 18
            y: 20
            text: root.skin.word("uptime", "Allumé depuis")
            color: root.skin.sky
            shade: root.skin.skyShade
        }
        PixelText {
            x: 18
            y: 46
            pixelSize: 4
            text: Clock.uptimeLabel
            color: root.skin.sky
            shade: root.skin.skyShade
        }

        Row {
            anchors.right: parent.right
            anchors.rightMargin: 14
            y: 14
            spacing: 6

            SideButton {
                visible: root.android
                icon: "edit"
                lit: root.editMode
                hint: root.editMode ? "Clic : ajouter ou retirer\nClic droit : changer la taille\nMolette : déplacer" : "Modifier les raccourcis"
                onClicked: root.editMode = !root.editMode
            }
            SideButton {
                icon: "restart_alt"
                hint: "Recharger Hyprland et Quickshell"
                onClicked: {
                    Quickshell.execDetached(["hyprctl", "reload"]);
                    Quickshell.reload(true);
                }
            }
            SideButton {
                icon: "settings"
                hint: "Réglages"
                onClicked: {
                    GlobalStates.sidebarRightOpen = false;
                    Quickshell.execDetached(["qs", "-p", Quickshell.shellPath("settings.qml")]);
                }
            }
            SideButton {
                icon: "power_settings_new"
                hint: "Session"
                tone: Style.alert
                onClicked: GlobalStates.sessionOpen = true
            }
        }

        Column {
            id: controls
            x: 12
            y: Style.panoramic ? root.skin.clearing : 142
            width: parent.width - 24
            spacing: root.skin.gap

            Plate {
                width: parent.width
                visible: root.sliders.enable && (root.sliders.showMic || root.sliders.showVolume || root.sliders.showBrightness)

                Loader {
                    width: parent.width
                    active: parent?.parent?.visible ?? false
                    sourceComponent: QuickSliders {}
                }
            }

            Plate {
                width: parent.width

                Loader {
                    id: panel
                    width: root.android ? parent.width : implicitWidth
                    anchors.horizontalCenter: parent.horizontalCenter
                    sourceComponent: root.android ? android : classic
                }
            }
        }

        News {
            x: 12
            width: parent.width - 24
            anchors.top: controls.bottom
            anchors.topMargin: root.skin.gap
            anchors.bottom: board.top
            anchors.bottomMargin: root.skin.gap
        }

        Board {
            id: board
            x: 12
            width: parent.width - 24
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 12
        }
    }

    Component {
        id: android
        AndroidQuickPanel {
            color: "transparent"
            padding: 0
            editMode: root.editMode
        }
    }

    Component {
        id: classic
        ClassicQuickPanel {
            color: "transparent"
        }
    }

    Connections {
        target: panel.item
        function onOpenAudioOutputDialog() {
            speakers.shown = true;
        }
        function onOpenAudioInputDialog() {
            microphones.shown = true;
        }
        function onOpenBluetoothDialog() {
            bluetooth.shown = true;
        }
        function onOpenNightLightDialog() {
            nightLight.shown = true;
        }
        function onOpenWifiDialog() {
            wifi.shown = true;
        }
    }

    SideDialog {
        id: speakers
        sourceComponent: VolumeDialog {
            isSink: true
        }
    }
    SideDialog {
        id: microphones
        sourceComponent: VolumeDialog {
            isSink: false
        }
    }
    SideDialog {
        id: bluetooth
        sourceComponent: BluetoothDialog {}
        onShownChanged: {
            if (!Bluetooth.defaultAdapter)
                return;
            if (shown)
                Bluetooth.defaultAdapter.enabled = true;
            Bluetooth.defaultAdapter.discovering = shown;
        }
    }
    SideDialog {
        id: nightLight
        sourceComponent: NightLightDialog {}
    }
    SideDialog {
        id: wifi
        sourceComponent: WifiDialog {}
        onShownChanged: {
            if (!shown)
                return;
            Network.enableWifi();
            Network.rescanWifi();
        }
    }
}
