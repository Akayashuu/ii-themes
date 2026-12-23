import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import qs
import qs.services
import qs.modules.common
import qs.modules.common.functions
import qs.modules.common.models
import qs.modules.common.widgets
import qs.modules.kit.core
import qs.modules.kit.sidebar

MouseArea {
    id: root
    required property var entry
    required property string query
    readonly property var skin: Style.skin
    readonly property string name: entry?.name ?? ""
    readonly property string raw: entry?.rawValue ?? ""
    readonly property bool monospaced: entry?.fontType === LauncherSearchResult.FontType.Monospace
    readonly property bool copied: raw !== "" && name === Quickshell.clipboardText
    readonly property bool chosen: containsMouse || focus
    readonly property color ink: chosen ? skin.facing(skin.glow) : skin.ink
    readonly property color dim: chosen ? ink : skin.dim
    readonly property var links: (name.match(/https?:\/\/[^\s<>"{}|\\^`[\]]+/gi) ?? []).filter(link => !link.includes("…"))
    readonly property var wording: ({ Open: "Ouvrir", Command: "Commande" })
    signal completed(string text)

    visible: entry?.shown ?? true
    height: line.implicitHeight + 12
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: run()

    function run() {
        GlobalStates.overviewOpen = false;
        entry.execute();
    }

    function underline(content) {
        if (query === "" || content === query || monospaced)
            return StringUtils.escapeHtml(content);
        const wanted = [...query.toLowerCase()];
        return [...content].map(letter => {
            const safe = StringUtils.escapeHtml(letter);
            if (letter.toLowerCase() !== wanted[0])
                return safe;
            wanted.shift();
            return `<u><font color="${skin.glow}">${safe}</font></u>`;
        }).join("");
    }

    Keys.onPressed: event => {
        if (event.key === Qt.Key_Delete && event.modifiers === Qt.ShiftModifier) {
            entry.actions.find(action => action.name === Translation.tr("Delete"))?.execute();
        } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            run();
            event.accepted = true;
        } else if (event.key === Qt.Key_Tab) {
            completed(name);
            event.accepted = true;
        }
    }

    Slab {
        anchors.fill: parent
        visible: root.chosen
        pressed: root.pressed
        color: root.skin.glow
    }

    RowLayout {
        id: line
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: 10
        anchors.rightMargin: 8
        anchors.verticalCenter: parent.verticalCenter
        spacing: 12

        Loader {
            Layout.preferredWidth: 34
            Layout.minimumHeight: 34
            visible: root.entry?.iconType !== LauncherSearchResult.IconType.None
            sourceComponent: {
                switch (root.entry?.iconType) {
                case LauncherSearchResult.IconType.Material:
                    return symbol;
                case LauncherSearchResult.IconType.Text:
                    return emoji;
                case LauncherSearchResult.IconType.System:
                    return picture;
                default:
                    return null;
                }
            }
        }

        ColumnLayout {
            id: words
            Layout.fillWidth: true
            spacing: 1

            KitLabel {
                visible: text !== "" && text !== Translation.tr("App")
                caps: true
                color: root.dim
                text: root.wording[root.entry?.type] ?? root.entry?.type ?? ""
            }
            RowLayout {
                spacing: 6

                KitIcon {
                    visible: root.copied
                    name: "check"
                    iconSize: 16
                    color: root.ink
                }
                Repeater {
                    model: root.query === root.name ? [] : root.links
                    delegate: Favicon {
                        required property string modelData
                        size: 16
                        url: modelData
                    }
                }
                KitLabel {
                    Layout.fillWidth: true
                    textFormat: Text.StyledText
                    elide: Text.ElideRight
                    maximumLineCount: 1
                    font.family: root.monospaced ? Appearance.font.family.monospace : Style.family
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                    color: root.ink
                    text: root.chosen ? StringUtils.escapeHtml(root.name) : root.underline(root.name)
                }
            }
            Loader {
                active: root.raw !== "" && Cliphist.entryIsImage(root.raw)
                visible: active
                sourceComponent: CliphistImage {
                    entry: root.raw
                    maxWidth: words.width
                    maxHeight: 140
                    blur: root.entry?.blurImage ?? false
                }
            }
        }

        KitLabel {
            visible: root.chosen
            font.weight: Font.Bold
            color: root.ink
            text: root.wording[root.entry?.verb || "Open"] ?? root.entry.verb
        }

        Repeater {
            model: (root.entry?.actions ?? []).slice(0, 4)
            delegate: SideButton {
                required property var modelData
                readonly property bool pictured: modelData.iconType === LauncherSearchResult.IconType.System && (modelData.iconName ?? "") !== ""
                implicitWidth: 32
                icon: pictured ? "" : modelData.iconName || "video_settings"
                hint: modelData.name
                onClicked: modelData.execute()

                IconImage {
                    anchors.centerIn: parent
                    visible: parent.pictured
                    implicitSize: 20
                    source: parent.pictured ? Quickshell.iconPath(parent.modelData.iconName) : ""
                }
            }
        }
    }

    Component {
        id: picture
        IconImage {
            implicitSize: 34
            source: Quickshell.iconPath(root.entry?.iconName ?? "", "image-missing")
        }
    }
    Component {
        id: symbol
        Item {
            implicitWidth: 34
            implicitHeight: 34

            KitIcon {
                anchors.centerIn: parent
                name: root.entry?.iconName ?? ""
                grain: 3
                iconSize: 28
                color: root.ink
            }
        }
    }
    Component {
        id: emoji
        KitLabel {
            horizontalAlignment: Text.AlignHCenter
            font.pixelSize: 24
            color: root.ink
            text: root.entry?.iconName ?? ""
        }
    }
}
