import QtQuick
import qs.modules.kit.controls
import qs.modules.kit.core

Panel {
    id: root
    visible: Settings.invalid
    hot: true
    title: Lang.tr("Unreadable configuration")

    KitLabel {
        width: parent.width
        wrapMode: Text.Wrap
        color: Style.skin.ink
        text: Lang.tr("The config.json file of ii-machines contains an error. The settings on this page are locked so that nothing gets overwritten.")
    }
    KitButton {
        icon: "edit"
        text: Lang.tr("Open the file")
        onClicked: Qt.openUrlExternally(`file://${Settings.path}`)
    }
}
