import QtQuick
import Quickshell
import qs.services
import qs.modules.common.functions
import qs.modules.kit.controls
import qs.modules.kit.core
import qs.modules.kit.notices

Item {
    id: root
    required property string modelData
    required property int index
    property bool expanded: false
    readonly property var group: Notifications.groupsByAppName[modelData] ?? null
    readonly property var notices: (group?.notifications ?? []).slice().reverse()
    readonly property int count: notices.length
    readonly property var latest: notices[0] ?? null
    readonly property bool critical: notices.some(Notices.isCritical)
    readonly property var skin: Style.skin

    width: ListView.view?.width ?? 0
    height: card.implicitHeight
    clip: true

    Behavior on height {
        NumberAnimation {
            duration: 160
            easing.type: Easing.OutCubic
        }
    }

    function leave() {
        swipe.leave(1);
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        onClicked: event => {
            if (event.button === Qt.MiddleButton)
                root.leave();
            else if (event.button === Qt.RightButton || !root.expanded)
                root.expanded = !root.expanded;
        }

        Swipe {
            id: swipe
            enabled: !root.expanded
            onDismissed: root.notices.map(notice => notice.notificationId).forEach(id => Notifications.discardNotification(id))
        }
    }

    Plate {
        id: card
        x: swipe.shift
        width: parent.width
        height: parent.height
        place: root.index
        hot: root.critical

        Item {
            width: parent.width
            height: 26

            NoticeIcon {
                id: emblem
                anchors.verticalCenter: parent.verticalCenter
                picture: root.count === 1 ? root.latest?.image ?? "" : ""
                icon: root.group?.appIcon ?? ""
                summary: root.latest?.summary ?? ""
            }
            KitLabel {
                anchors.left: emblem.right
                anchors.leftMargin: 9
                anchors.right: moment.left
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                elide: Text.ElideRight
                font.weight: Font.Bold
                color: root.critical ? Style.alert : root.skin.glow
                text: root.group?.appName || Lang.tr("System")
            }
            KitLabel {
                id: moment
                anchors.right: unfold.left
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                font.pixelSize: 11
                color: root.skin.dim
                text: NotificationUtils.getFriendlyNotifTimeString(root.group?.time ?? 0)
            }
            KitButton {
                id: unfold
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                implicitHeight: 24
                icon: root.expanded ? "keyboard_arrow_up" : "keyboard_arrow_down"
                text: root.count > 1 ? `${root.count}` : ""
                hint: root.expanded ? Lang.tr("Collapse") : Lang.tr("Expand (right click works too)")
                onClicked: root.expanded = !root.expanded
            }
        }

        Repeater {
            model: ScriptModel {
                values: root.expanded ? root.notices : root.notices.slice(0, 2)
            }
            delegate: NoticeSheet {
                required property var modelData
                required property int index
                width: parent?.width ?? 0
                notice: modelData
                expanded: root.expanded
                alone: root.count === 1
                opacity: !root.expanded && index === 1 && root.count > 2 ? 0.6 : 1
            }
        }
    }
}
