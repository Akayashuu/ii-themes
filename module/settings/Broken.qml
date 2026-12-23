import QtQuick
import qs.modules.kit.core
import qs.modules.kit.sidebar

Plate {
    id: root
    visible: Settings.invalid
    hot: true
    title: "Configuration illisible"

    KitLabel {
        width: parent.width
        wrapMode: Text.Wrap
        color: Style.skin.ink
        text: "Le fichier config.json d'ii-machines contient une erreur. Les réglages de cette page sont bloqués pour ne rien écraser."
    }
    SideButton {
        icon: "edit"
        text: "Ouvrir le fichier"
        onClicked: Qt.openUrlExternally(`file://${Settings.path}`)
    }
}
