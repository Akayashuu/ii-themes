import QtQuick
import qs.modules.kit.controls
import qs.modules.kit.core

Plate {
    id: root
    required property var context
    required property bool controlled
    required property bool refused
    required property bool checking
    readonly property bool parted: Style.panelForm === "islands"
    readonly property string verdict: refused ? Lang.tr("Incorrect password") : checking ? Lang.tr("Checking") : skin.word("locked", Lang.tr("Session locked"))

    hot: refused
    bare: Style.panelForm !== "horizon"
    title: bare ? "" : verdict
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

    component Berth: Item {
        default property alias content: hold.data
        readonly property int rim: root.parted ? 14 : 0
        width: parent.width
        height: hold.height + rim * 2

        Rectangle {
            anchors.fill: parent
            visible: root.parted
            radius: root.skin.radius
            color: Style.barGround
            border.width: Math.max(1, root.skin.border)
            border.color: root.refused ? root.skin.alarm : root.skin.edge
        }
        Item {
            id: hold
            x: parent.rim
            y: x
            width: parent.width - x * 2
            height: childrenRect.height
        }
    }

    Berth {
        LockField {
            id: field
            width: parent.width - confirm.width - 8
            context: root.context
            controlled: root.controlled
        }
        KitButton {
            id: confirm
            anchors.right: parent.right
            width: 54
            implicitHeight: field.implicitHeight
            enabled: !root.checking
            lit: true
            lively: false
            tone: root.refused ? root.skin.alarm : root.skin.glow
            icon: guard.wanted?.icon ?? (root.controlled ? "coffee" : "arrow_right_alt")
            onClicked: root.context.tryUnlock()
        }
    }
    Berth {
        LockGuard {
            id: guard
            width: parent.width
            context: root.context
        }
    }
}
