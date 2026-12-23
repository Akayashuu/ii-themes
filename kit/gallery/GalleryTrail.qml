import QtQuick
import qs.services
import qs.modules.common.functions
import qs.modules.kit.controls
import qs.modules.kit.core

Item {
    id: root
    property bool typing: false

    signal finished()

    implicitHeight: Style.controlHeight

    function type() {
        typing = true;
        address.text = Curator.place;
        address.take();
    }

    Row {
        id: turns
        spacing: 4

        KitButton {
            icon: "chevron_left"
            hint: Lang.tr("Previous folder")
            onClicked: Wallpapers.navigateBack()
        }
        KitButton {
            icon: "chevron_right"
            hint: Lang.tr("Next folder")
            onClicked: Wallpapers.navigateForward()
        }
        KitButton {
            icon: "keyboard_arrow_up"
            hint: Lang.tr("Parent folder")
            onClicked: Wallpapers.navigateUp()
        }
    }

    Row {
        visible: !root.typing
        x: turns.width + 10
        spacing: 2

        Repeater {
            model: Curator.trail
            delegate: KitButton {
                required property var modelData
                required property int index
                quiet: true
                lit: index === Curator.trail.length - 1
                text: modelData.name
                onClicked: lit ? root.type() : Curator.visit(modelData.path)
            }
        }
    }

    KitField {
        id: address
        visible: root.typing
        x: turns.width + 10
        width: parent.width - x
        height: Style.controlHeight
        label: Lang.tr("Path of a folder")
        onSubmitted: {
            Curator.visit(FileUtils.trimFileProtocol(text));
            root.typing = false;
            root.finished();
        }
        onAbandoned: {
            root.typing = false;
            root.finished();
        }
    }
}
