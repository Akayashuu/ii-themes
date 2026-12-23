import QtQuick
import Quickshell
import qs
import qs.services
import qs.modules.common
import qs.modules.kit.core
import qs.modules.kit.sidebar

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

    implicitWidth: tools.x + tools.width + 370
    implicitHeight: 96

    function switchTo(kind) {
        const bare = root.kind === "" ? query : query.slice(prefixes[root.kind].length);
        reworded((prefixes[kind] ?? "") + bare);
    }

    SeekerVista {
        anchors.right: parent.right
        width: 450
        height: parent.height
    }

    SeekerVeil {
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
        x: 8
        y: 8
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
        text: modes.caption || root.skin.word("search", "Chercher, calculer, lancer")
    }

    TextInput {
        id: field
        anchors.verticalCenter: badge.verticalCenter
        x: badge.x + badge.width + 14
        width: root.width - x - 14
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
        x: 8
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 6
        kind: root.kind
        onPicked: kind => root.switchTo(kind)
    }

    Row {
        id: tools
        x: modes.x + modes.width + 16
        anchors.verticalCenter: modes.verticalCenter
        spacing: 5

        SideButton {
            icon: "image_search"
            hint: Translation.tr("Google Lens")
            onClicked: {
                GlobalStates.overviewOpen = false;
                Quickshell.execDetached(["qs", "-p", Quickshell.shellPath(""), "ipc", "call", "region", "search"]);
            }
        }
        SideButton {
            icon: "music_cast"
            hint: Translation.tr("Recognize music")
            lit: SongRec.running
            onClicked: SongRec.toggleRunning()
        }
    }
}
