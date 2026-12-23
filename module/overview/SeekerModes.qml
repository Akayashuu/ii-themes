import QtQuick
import qs.modules.common
import qs.modules.kit.core
import qs.modules.kit.sidebar

Row {
    id: root
    required property string kind
    property string hovered: ""
    signal picked(string kind)

    readonly property var modes: [
        {
            kind: "app",
            icon: "apps",
            label: "Applications"
        },
        {
            kind: "math",
            icon: "calculate",
            label: "Calculer"
        },
        {
            kind: "emojis",
            icon: "add_reaction",
            label: "Emojis"
        },
        {
            kind: "clipboard",
            icon: "content_paste_search",
            label: "Presse-papiers"
        },
        {
            kind: "shellCommand",
            icon: "terminal",
            label: "Lancer une commande"
        },
        {
            kind: "webSearch",
            icon: "travel_explore",
            label: "Chercher sur le web"
        },
        {
            kind: "action",
            icon: "settings_suggest",
            label: "Actions"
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
        delegate: SideButton {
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
