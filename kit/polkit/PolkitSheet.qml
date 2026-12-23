import QtQuick
import qs.modules.kit.controls
import qs.modules.kit.core

Panorama {
    id: root
    required property var plea
    readonly property var skin: Style.skin

    implicitWidth: 480
    implicitHeight: desk.y + desk.implicitHeight + 12
    vitals: plea.vitals
    relief: [0.3, 0.45, 0.6, 0.42, 0.5, 0.35]
    module: "polkit"

    PixelText {
        x: 15
        y: 15
        text: root.skin.word("polkit", Lang.tr("Authentication"))
        color: root.skin.sky
        shade: root.skin.skyShade
    }
    PixelText {
        anchors.right: parent.right
        anchors.rightMargin: 15
        y: 15
        text: root.plea.stateLabel
        color: root.plea.refused ? root.skin.alarm : root.skin.skyDim
        shade: root.skin.skyShade
    }

    Plate {
        id: desk
        x: 12
        y: root.skin.clearing + 14
        width: parent.width - 24
        hot: root.plea.refused

        KitLabel {
            width: parent.width
            wrapMode: Text.Wrap
            font.pixelSize: 14
            color: root.skin.ink
            text: root.plea.message
        }
        KitField {
            id: field
            width: parent.width
            implicitHeight: 40
            secret: root.plea.masked
            enabled: root.plea.ready
            label: root.plea.prompt
            onTextChanged: root.plea.typed = text.length
            onSubmitted: root.plea.answer(text)
            onAbandoned: root.plea.cancel()
            Component.onCompleted: take()

            Connections {
                target: root.plea
                function onRenewed() {
                    field.text = "";
                    field.take();
                }
            }
        }
        Row {
            anchors.right: parent.right
            spacing: root.skin.gap

            KitButton {
                implicitHeight: 36
                text: Lang.tr("Cancel")
                onClicked: root.plea.cancel()
            }
            KitButton {
                implicitHeight: 36
                lit: true
                lively: false
                enabled: root.plea.ready
                icon: "lock"
                text: Lang.tr("Allow")
                onClicked: root.plea.answer(field.text)
            }
        }
    }
}
