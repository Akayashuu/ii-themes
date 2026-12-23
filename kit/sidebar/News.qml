import QtQuick
import Quickshell
import qs.services
import qs.modules.common.widgets
import qs.modules.kit.controls
import qs.modules.kit.core

Item {
    id: root
    property bool crowned: false
    readonly property var skin: Style.skin
    readonly property real clearance: ledger.height + root.skin.gap

    StyledListView {
        id: list
        anchors.fill: parent
        anchors.topMargin: root.crowned ? root.clearance : 0
        anchors.bottomMargin: root.crowned ? 0 : root.clearance
        clip: true
        spacing: root.skin.gap
        popin: false
        model: ScriptModel {
            values: Notifications.appNameList
        }
        delegate: NewsGroup {}
    }

    Plate {
        anchors.horizontalCenter: list.horizontalCenter
        y: root.crowned ? list.y : list.y + (list.height - height) / 2
        visible: Drawer.count === 0 && list.height > height
        width: 210

        Item {
            width: parent.width
            height: 50

            PixelSprite {
                id: sleeper
                anchors.horizontalCenter: parent.horizontalCenter
                y: 2
                pixelSize: 3
                frames: Notifications.silent ? PixelArt.sleepingCat : PixelArt.cat
                color: root.skin.ink
                inks: ({ e: root.skin.glow })
            }
        }
        KitLabel {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            color: root.skin.dim
            text: Notifications.silent ? Lang.tr("Do not disturb") : Lang.tr("Nothing to report")
        }
    }

    Item {
        id: ledger
        y: root.crowned ? 0 : parent.height - height
        width: parent.width
        height: 30

        KitButton {
            id: hush
            icon: Notifications.silent ? "notifications_paused" : "notifications_active"
            text: Lang.tr("Silent")
            lit: Notifications.silent
            hint: Lang.tr("Stop showing notifications on the screen")
            onClicked: Notifications.silent = !Notifications.silent
        }
        Slab {
            anchors.left: hush.right
            anchors.leftMargin: root.skin.gap
            anchors.right: sweep.left
            anchors.rightMargin: root.skin.gap
            height: parent.height
            raised: false

            KitLabel {
                anchors.centerIn: parent
                font.pixelSize: 12
                color: root.skin.ink
                text: Drawer.count === 0 ? Lang.tr("No notification") : Lang.many(Drawer.count, "%1 notification", "%1 notifications")
            }
        }
        KitButton {
            id: sweep
            anchors.right: parent.right
            enabled: Drawer.count > 0
            icon: "delete"
            text: Lang.tr("Clear")
            onClicked: Notifications.discardAllNotifications()
        }
    }
}
