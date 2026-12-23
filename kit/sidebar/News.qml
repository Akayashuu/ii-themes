import QtQuick
import Quickshell
import qs.services
import qs.modules.common.widgets
import qs.modules.kit.controls
import qs.modules.kit.core

Item {
    id: root
    readonly property var skin: Style.skin

    StyledListView {
        id: list
        anchors.fill: parent
        anchors.bottomMargin: footer.height + root.skin.gap
        clip: true
        spacing: root.skin.gap
        popin: false
        model: ScriptModel {
            values: Notifications.appNameList
        }
        delegate: NewsGroup {}
    }

    Plate {
        anchors.centerIn: list
        visible: Drawer.count === 0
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
        id: footer
        anchors.bottom: parent.bottom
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
