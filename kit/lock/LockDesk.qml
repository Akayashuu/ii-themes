import QtQuick
import qs.modules.kit.controls
import qs.modules.kit.core

Plate {
    id: root
    required property var context
    required property bool controlled
    required property bool refused
    required property bool checking

    width: 470
    hot: refused
    title: refused ? Lang.tr("Incorrect password") : checking ? Lang.tr("Checking") : skin.word("locked", Lang.tr("Session locked"))
    transform: Translate {
        id: recoil
    }

    onRefusedChanged: {
        if (refused)
            shaking.restart();
    }

    function take() {
        field.take();
    }

    SequentialAnimation {
        id: shaking
        loops: 2

        NumberAnimation {
            target: recoil
            property: "x"
            to: -18
            duration: 45
        }
        NumberAnimation {
            target: recoil
            property: "x"
            to: 18
            duration: 70
        }
        NumberAnimation {
            target: recoil
            property: "x"
            to: 0
            duration: 45
        }
    }

    Row {
        width: parent.width
        spacing: 8

        LockField {
            id: field
            width: parent.width - confirm.width - parent.spacing
            context: root.context
            controlled: root.controlled
        }
        KitButton {
            id: confirm
            width: 54
            implicitHeight: field.implicitHeight
            enabled: !root.checking
            lit: true
            lively: false
            tone: root.refused ? Style.alert : root.skin.glow
            icon: guard.wanted?.icon ?? (root.controlled ? "coffee" : "arrow_right_alt")
            onClicked: root.context.tryUnlock()
        }
    }

    LockGuard {
        id: guard
        width: parent.width
        context: root.context
    }
}
