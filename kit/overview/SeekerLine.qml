import QtQuick
import Quickshell
import qs
import qs.services
import qs.modules.common
import qs.modules.kit.controls
import qs.modules.kit.core

Item {
    id: root
    required property string query
    readonly property alias input: field
    readonly property var skin: Style.skin
    readonly property var prefixes: Config.options.search.prefix
    readonly property string kind: modes.modes.find(mode => query.startsWith(prefixes[mode.kind]))?.kind ?? ""
    signal confirmed
    signal completed
    signal reworded(string text)

    readonly property string form: Style.panelForm
    readonly property bool abreast: form === "strip"
    readonly property real berth: form === "capsule" ? screen.width + 16 : form === "horizon" ? 8 : 0
    readonly property int lift: form === "horizon" ? 8 : 0
    readonly property real tray: modes.width + 16 + tools.width

    implicitWidth: ({ islands: 640, capsule: berth + tray + 8, strip: tray + 440 })[form] ?? berth + tray + 370
    implicitHeight: ({ islands: 98, strip: 44 })[form] ?? 96

    function switchTo(kind) {
        const bare = root.kind === "" ? query : query.slice(prefixes[root.kind].length);
        reworded((prefixes[kind] ?? "") + bare);
    }

    SeekerVista {
        id: screen
        x: root.form === "capsule" ? 0 : parent.width - width
        visible: root.form === "horizon" || root.form === "capsule"
        width: root.form === "capsule" ? 150 : 450
        height: parent.height
    }
    Rectangle {
        anchors.fill: screen
        visible: root.form === "capsule"
        color: "transparent"
        border.width: Math.max(1, Style.skin.border)
        border.color: Style.skin.edge
    }

    SeekerVeil {
        visible: root.form === "horizon"
        height: parent.height
        width: Math.min(root.width + 160, Math.max(tools.x + tools.width, field.x + field.contentWidth) + 150)

        Behavior on width {
            NumberAnimation {
                duration: 220
                easing.type: Easing.OutCubic
            }
        }
    }

    Slab {
        id: badge
        x: root.berth
        y: root.lift
        width: 44
        height: 44
        color: root.skin.glow

        KitIcon {
            anchors.centerIn: parent
            name: modes.icon
            grain: 3
            iconSize: 26
            color: root.skin.facing(root.skin.glow)
        }
    }

    KitLabel {
        readonly property bool bare: root.kind !== "" && root.query === root.prefixes[root.kind]
        visible: field.text === "" || bare
        anchors.verticalCenter: badge.verticalCenter
        x: field.x + 14 + (bare ? field.contentWidth : 0)
        font.pixelSize: field.font.pixelSize
        color: root.skin.dim
        text: modes.caption || root.skin.word("search", Lang.tr("Search, calculate, launch"))
    }

    TextInput {
        id: field
        anchors.verticalCenter: badge.verticalCenter
        x: badge.x + badge.width + 14
        width: (root.abreast ? modes.x : root.width) - x - 14
        clip: true
        focus: GlobalStates.overviewOpen
        selectByMouse: true
        color: root.skin.ink
        selectionColor: root.skin.glow
        selectedTextColor: root.skin.facing(root.skin.glow)
        font.family: Style.family
        font.pixelSize: 21
        font.weight: Font.DemiBold
        cursorDelegate: SeekerCaret {
            active: field.activeFocus
        }

        onTextChanged: LauncherSearch.query = text
        onAccepted: root.confirmed()
        Keys.onTabPressed: root.completed()
    }

    SeekerModes {
        id: modes
        x: root.abreast ? root.width - root.tray : root.berth
        y: root.abreast ? (root.height - height) / 2 : root.height - height - (root.form === "islands" ? 0 : 6)
        kind: root.kind
        onPicked: kind => root.switchTo(kind)
    }

    Row {
        id: tools
        x: modes.x + modes.width + 16
        anchors.verticalCenter: modes.verticalCenter
        spacing: 5

        KitButton {
            icon: "image_search"
            hint: Lang.tr("Google Lens")
            onClicked: {
                GlobalStates.overviewOpen = false;
                Quickshell.execDetached(["qs", "-p", Quickshell.shellPath(""), "ipc", "call", "region", "search"]);
            }
        }
        KitButton {
            icon: "music_cast"
            hint: Lang.tr("Recognize music")
            lit: SongRec.running
            onClicked: SongRec.toggleRunning()
        }
    }
}
