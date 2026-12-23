import QtQuick
import qs.modules.kit.controls
import qs.modules.kit.core

Sheet {
    id: root
    readonly property string guide: "https://github.com/Akayashuu/ii-themes/blob/main/docs/extensions.md"
    readonly property var extensions: Modules.names.filter(name => Object.keys(Modules.plugsOf(name)).length > 0)

    Broken {}

    Repeater {
        model: root.extensions
        delegate: ExtensionPanel {
            required property string modelData
            enabled: !Settings.invalid
            module: modelData
        }
    }

    Panel {
        title: Lang.tr("Add an extension")
        note: Lang.tr("An extension runs with your rights: only add those you trust.")

        KitLabel {
            width: parent.width
            wrapMode: Text.Wrap
            color: Style.skin.ink
            text: Lang.tr("In a terminal, give the address of its repository or its folder:")
        }
        KitLabel {
            width: parent.width
            wrapMode: Text.WrapAnywhere
            font.family: "monospace"
            color: Style.skin.glow
            text: "ii-themes extension add https://github.com/Akayashuu/cryptobar"
        }
        KitButton {
            icon: "info"
            text: Lang.tr("Write an extension")
            onClicked: Qt.openUrlExternally(root.guide)
        }
    }
}
