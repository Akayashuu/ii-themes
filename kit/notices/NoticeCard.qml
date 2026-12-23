import QtQuick
import Quickshell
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
    readonly property string form: Style.panelForm
    readonly property string application: group?.appName || Lang.tr("System")
    readonly property string aside: notices.length > 1 ? `×${notices.length}` : Notices.momentOf(group)
    readonly property int margin: ({ capsule: 14, strip: 16 })[form] ?? Style.skin.padding
    readonly property int crown: form === "capsule" ? 40 : margin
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

    Item {
        id: card
        x: swipe.shift
        width: parent.width
        height: parent.height
        implicitHeight: root.crown + Math.max(emblem.implicitHeight, words.implicitHeight) + (gauge.visible ? gauge.height + 7 : 0) + root.margin

        NoticeFrame {
            anchors.fill: parent
            form: root.form
            hot: root.critical
            place: root.index
            timed: root.countdown.timer !== null
            ratio: root.countdown.ratio
            title: root.application
            aside: root.aside
        }

        Porthole {
            id: emblem
            x: root.margin
            y: root.crown
            scenic: root.form === "horizon"
            vitals: root.vitals
            picture: root.latest?.image ?? ""
            icon: root.group?.appIcon ?? ""
            summary: root.latest?.summary ?? ""
        }

        Column {
            id: words
            x: emblem.x + emblem.implicitWidth + 12
            y: root.crown + Math.max(0, root.form === "islands" ? (emblem.implicitHeight - implicitHeight) / 2 : 0)
            width: parent.width - x - root.margin

            NoticeWords {
                visible: !root.expanded
                width: parent.width
                latest: root.latest
                application: root.application
                aside: root.aside
                critical: root.critical
                form: root.form
            }

            Column {
                visible: root.expanded
                width: parent.width
                spacing: 5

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
            id: gauge
            visible: root.countdown.timer !== null && (root.form === "horizon" || root.form === "capsule")
            x: root.margin
            y: parent.height - root.margin - height
            width: parent.width - root.margin * 2
            ink: root.critical ? Style.skin.alarm : Style.skin.glow
            ratio: root.countdown.ratio
        }
    }
}
