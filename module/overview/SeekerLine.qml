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
    required property bool stretching
    readonly property alias input: field
    readonly property var skin: Style.skin
    readonly property var kinds: ({
        action: "settings_suggest",
        app: "apps",
        clipboard: "content_paste_search",
        emojis: "add_reaction",
        math: "calculate",
        shellCommand: "terminal",
        webSearch: "travel_explore"
    })
    readonly property string kind: Object.keys(kinds).find(name => query.startsWith(Config.options.search.prefix[name])) ?? ""
    signal confirmed
    signal completed

    implicitWidth: strip.implicitWidth
    implicitHeight: 40

    Row {
        id: strip
        spacing: 8

        Slab {
            width: 40
            height: 40
            color: root.skin.glow

            KitIcon {
                anchors.centerIn: parent
                name: root.kinds[root.kind] ?? "search"
                grain: 3
                iconSize: 24
                color: root.skin.facing(root.skin.glow)
            }
        }

        Slab {
            width: root.query === "" ? Appearance.sizes.searchWidthCollapsed + 30 : Appearance.sizes.searchWidth + 60
            height: 40
            raised: false
            color: Qt.tint(Style.barGround, Qt.alpha(root.skin.ink, 0.1))

            Behavior on width {
                enabled: root.stretching
                NumberAnimation {
                    duration: 260
                    easing.type: Easing.OutCubic
                }
            }

            KitLabel {
                visible: field.text === ""
                anchors.verticalCenter: parent.verticalCenter
                x: 22
                width: parent.width - 34
                elide: Text.ElideRight
                color: root.skin.dim
                text: root.skin.word("search", "Chercher, calculer, lancer")
            }

            TextInput {
                id: field
                anchors.verticalCenter: parent.verticalCenter
                x: 12
                width: parent.width - 24
                clip: true
                focus: GlobalStates.overviewOpen
                selectByMouse: true
                color: root.skin.ink
                selectionColor: root.skin.glow
                selectedTextColor: root.skin.facing(root.skin.glow)
                font.family: Style.family
                font.pixelSize: 15
                font.weight: Font.DemiBold
                cursorDelegate: SeekerCaret {
                    active: field.activeFocus
                }

                onTextChanged: LauncherSearch.query = text
                onAccepted: root.confirmed()
                Keys.onTabPressed: event => root.completed()
            }
        }

        SideButton {
            height: 40
            width: 40
            icon: "image_search"
            hint: Translation.tr("Google Lens")
            onClicked: {
                GlobalStates.overviewOpen = false;
                Quickshell.execDetached(["qs", "-p", Quickshell.shellPath(""), "ipc", "call", "region", "search"]);
            }
        }
        SideButton {
            height: 40
            width: 40
            icon: "music_cast"
            hint: Translation.tr("Recognize music")
            lit: SongRec.running
            onClicked: SongRec.toggleRunning()
        }
    }
}
