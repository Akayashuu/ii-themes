import QtQuick
import qs.modules.kit.controls
import qs.modules.kit.core

Cabin {
    id: root
    property bool pinned: false
    property real excitement: 0

    signal pinToggled()
    signal closed()

    berth: 170
    implicitWidth: pad.implicitWidth + berth + margin * 2
    implicitHeight: pad.implicitHeight + margin * 2
    title: Style.skin.word("keyboard", Lang.tr("Keyboard"))
    vitals: ({ awake: true, asleep: false, level: 0.4 + excitement * 0.6, agitation: excitement, stormy: false })

    desk: Row {
        spacing: 8

        KitButton {
            icon: "keep"
            hint: Lang.tr("Keep the keyboard above the windows")
            lit: root.pinned
            onClicked: root.pinToggled()
        }
        KitButton {
            icon: "keyboard_hide"
            hint: Lang.tr("Close")
            onClicked: root.closed()
        }
    }

    KeyPad {
        id: pad
        anchors.fill: parent
        onStruck: settling.restart()
    }

    NumberAnimation {
        id: settling
        target: root
        property: "excitement"
        from: 1
        to: 0
        duration: 1800
    }
}
