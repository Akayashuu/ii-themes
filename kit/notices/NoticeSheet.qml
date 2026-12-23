import QtQuick
import Quickshell
import qs
import qs.services
import qs.modules.common.functions
import qs.modules.common.widgets
import qs.modules.kit.controls
import qs.modules.kit.core

Item {
    id: root
    required property var notice
    required property bool expanded
    required property bool alone
    readonly property var skin: Style.skin
    readonly property string body: NotificationUtils.processNotificationBody(notice?.body ?? "", (notice?.appName || notice?.summary) ?? "").replace(/\n/g, "<br/>")
    readonly property string picture: alone ? "" : notice?.image ?? ""

    implicitHeight: expanded ? sheet.implicitHeight + 16 : 17

    KitLabel {
        id: headline
        visible: !root.expanded
        width: Math.min(implicitWidth, parent.width * (root.body ? 0.6 : 1))
        elide: Text.ElideRight
        font.weight: Font.DemiBold
        color: root.skin.ink
        text: root.notice?.summary ?? ""
    }
    KitLabel {
        visible: !root.expanded
        x: headline.width + 8
        width: parent.width - x
        elide: Text.ElideRight
        maximumLineCount: 1
        wrapMode: Text.Wrap
        textFormat: Text.StyledText
        color: root.skin.dim
        text: root.body
    }

    Loader {
        id: swiping
        anchors.fill: parent
        active: root.expanded

        sourceComponent: MouseArea {
            readonly property alias shift: swipe.shift
            acceptedButtons: Qt.MiddleButton
            onClicked: leave()

            function leave() {
                swipe.leave(1);
            }

            Swipe {
                id: swipe
                onDismissed: Notifications.discardNotification(root.notice.notificationId)
            }
        }
    }

    Item {
        visible: root.expanded
        x: swiping.item?.shift ?? 0
        width: parent.width
        height: parent.height

        Slab {
            anchors.fill: parent
            raised: false
            color: Qt.tint(Style.barGround, Qt.alpha(root.notice && Notices.isCritical(root.notice) ? Style.alert : root.skin.ink, 0.12))
        }

        Column {
            id: sheet
            x: 10
            y: 8
            width: parent.width - 20
            spacing: 6

            Row {
                width: parent.width
                spacing: 8

                NoticeIcon {
                    id: portrait
                    visible: root.picture !== ""
                    picture: root.picture
                }
                KitLabel {
                    width: parent.width - (portrait.visible ? portrait.width + 8 : 0)
                    wrapMode: Text.Wrap
                    font.weight: Font.Bold
                    color: root.skin.ink
                    text: root.notice?.summary ?? ""
                }
            }

            StyledText {
                visible: root.body !== ""
                width: parent.width
                wrapMode: Text.Wrap
                textFormat: Text.RichText
                font.family: Style.family
                font.pixelSize: 13
                color: root.skin.ink
                linkColor: root.skin.glow
                text: `<style>img{max-width:${Math.floor(width)}px;}</style>${root.body}`
                onLinkActivated: link => {
                    Qt.openUrlExternally(link);
                    GlobalStates.sidebarRightOpen = false;
                }

                PointingHandLinkHover {}
            }

            Flow {
                width: parent.width
                spacing: 6

                KitButton {
                    implicitHeight: 26
                    icon: "close"
                    text: Lang.tr("Close")
                    onClicked: swiping.item?.leave()
                }

                Repeater {
                    model: root.notice?.actions ?? []
                    delegate: KitButton {
                        required property var modelData
                        implicitHeight: 26
                        lit: true
                        text: modelData.text
                        onClicked: Notifications.attemptInvokeAction(root.notice.notificationId, modelData.identifier)
                    }
                }

                KitButton {
                    implicitHeight: 26
                    icon: copied.running ? "inventory" : "content_copy"
                    text: copied.running ? Lang.tr("Copied") : Lang.tr("Copy")
                    onClicked: {
                        Quickshell.clipboardText = root.notice.body;
                        copied.restart();
                    }

                    Timer {
                        id: copied
                        interval: 1500
                    }
                }
            }
        }
    }
}
