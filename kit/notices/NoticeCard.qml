import QtQuick
import Quickshell
import qs.services
import qs.modules.common.functions
import qs.modules.common.widgets
import qs.modules.kit.controls
import qs.modules.kit.core

Item {
    id: root
    required property string modelData
    required property int index
    property bool expanded: false
    readonly property var group: Notices.groupOf(modelData)
    readonly property var notices: (group?.notifications ?? []).slice().reverse()
    readonly property var latest: notices[0] ?? null
    readonly property bool critical: notices.some(Notices.isCritical)
    readonly property bool hovered: hovering.hovered
    readonly property var skin: Style.skin
    readonly property string body: NotificationUtils.processNotificationBody(latest?.body ?? "", (latest?.appName || latest?.summary) ?? "").replace(/\n/g, "<br/>")
    readonly property var actions: (latest?.actions ?? []).filter(action => action.text !== "").slice(0, 3)
    readonly property var vitals: ({
        awake: true,
        asleep: false,
        level: Math.min(1, 0.35 + notices.length * 0.15),
        agitation: Math.min(1, 0.2 + notices.length * 0.15),
        stormy: critical
    })

    implicitHeight: card.implicitHeight

    HoverHandler {
        id: hovering
        onHoveredChanged: {
            if (hovered)
                Notices.hold(root.notices);
            else
                Notices.release(root.notices);
        }
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        onClicked: event => {
            if (event.button === Qt.MiddleButton)
                swipe.leave(1);
            else if (event.button === Qt.RightButton || !root.expanded)
                root.expanded = !root.expanded;
        }

        Swipe {
            id: swipe
            enabled: !root.expanded
            onDismissed: Notices.discard(root.notices)
        }
    }

    property Countdown countdown: Countdown {
        timer: root.latest?.timer ?? null
        held: root.hovered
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
            height: Math.max(emblem.implicitHeight, words.implicitHeight)

            Porthole {
                id: emblem
                vitals: root.vitals
                picture: root.latest?.image ?? ""
                icon: root.group?.appIcon ?? ""
                summary: root.latest?.summary ?? ""
            }

            Column {
                id: words
                x: emblem.implicitWidth + 12
                width: parent.width - x
                spacing: 5

                Item {
                    width: parent.width
                    height: 18

                    KitLabel {
                        anchors.left: parent.left
                        anchors.right: moment.left
                        anchors.rightMargin: 8
                        elide: Text.ElideRight
                        font.weight: Font.Bold
                        color: root.critical ? Style.alert : root.skin.glow
                        text: root.group?.appName || Lang.tr("System")
                    }
                    KitLabel {
                        id: moment
                        anchors.right: parent.right
                        color: root.skin.dim
                        text: root.notices.length > 1 ? `×${root.notices.length}` : NotificationUtils.getFriendlyNotifTimeString(root.group?.time ?? 0)
                    }
                }
                KitLabel {
                    visible: !root.expanded
                    width: parent.width
                    elide: Text.ElideRight
                    font.pixelSize: 14
                    font.weight: Font.Bold
                    color: root.skin.ink
                    text: root.latest?.summary ?? ""
                }
                StyledText {
                    visible: !root.expanded && root.body !== ""
                    width: parent.width
                    wrapMode: Text.Wrap
                    maximumLineCount: 2
                    elide: Text.ElideRight
                    textFormat: Text.StyledText
                    font.family: Style.family
                    font.pixelSize: 13
                    color: Qt.tint(Style.barGround, Qt.alpha(root.skin.ink, 0.8))
                    linkColor: root.skin.glow
                    text: root.body
                }
                Flow {
                    visible: !root.expanded && root.actions.length > 0
                    width: parent.width
                    spacing: 6

                    Repeater {
                        model: root.actions
                        delegate: KitButton {
                            required property var modelData
                            implicitHeight: 26
                            text: modelData.text
                            onClicked: Notifications.attemptInvokeAction(root.latest.notificationId, modelData.identifier)
                        }
                    }
                }

                Repeater {
                    model: ScriptModel {
                        values: root.expanded ? root.notices : []
                    }
                    delegate: NoticeSheet {
                        required property var modelData
                        width: parent?.width ?? 0
                        notice: modelData
                        expanded: true
                        alone: root.notices.length === 1
                    }
                }
            }
        }

        Meter {
            visible: root.countdown.timer !== null
            width: parent.width
            ink: root.critical ? Style.alert : root.skin.glow
            ratio: root.countdown.ratio
        }
    }
}
