import QtQuick
import qs.modules.common
import qs.modules.kit.controls
import qs.modules.kit.core

Row {
    id: root
    required property string kind
    property string hovered: ""
    signal picked(string kind)

    readonly property var modes: [
        {
            kind: "app",
            icon: "apps",
            label: Lang.tr("Applications")
        },
        {
            kind: "math",
            icon: "calculate",
            label: Lang.tr("Calculate")
        },
        {
            kind: "emojis",
            icon: "add_reaction",
            label: Lang.tr("Emojis")
        },
        {
            kind: "clipboard",
            icon: "content_paste_search",
            label: Lang.tr("Clipboard")
        },
        {
            kind: "shellCommand",
            icon: "terminal",
            label: Lang.tr("Run a command")
        },
        {
            kind: "webSearch",
            icon: "travel_explore",
            label: Lang.tr("Search the web")
        },
        {
            kind: "action",
            icon: "settings_suggest",
            label: Lang.tr("Actions")
        }
    ]
    readonly property string icon: find(kind)?.icon ?? "search"
    readonly property string caption: find(hovered || kind)?.label ?? ""

    function find(name) {
        return modes.find(mode => mode.kind === name);
    }

    spacing: 5

    Repeater {
        model: root.modes
        delegate: KitButton {
            required property var modelData
            text: Config.options.search.prefix[modelData.kind]
            icon: modelData.icon
            lit: root.kind === modelData.kind
            onClicked: root.picked(lit ? "" : modelData.kind)
            onHoveredChanged: {
                if (hovered)
                    root.hovered = modelData.kind;
                else if (root.hovered === modelData.kind)
                    root.hovered = "";
            }
        }
    }
}
