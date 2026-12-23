import QtQuick
import qs.services
import qs.modules.common.widgets
import qs.modules.kit.controls
import qs.modules.kit.core

Column {
    id: root
    required property var latest
    required property string application
    required property string aside
    required property bool critical
    required property string form
    readonly property var skin: Style.skin
    readonly property string body: Notices.bodyOf(latest)
    readonly property var actions: (latest?.actions ?? []).filter(action => action.text !== "").slice(0, 3)
    readonly property bool compact: form === "islands"

    spacing: compact ? 2 : 5

    Item {
        width: parent.width
        height: 18
        visible: !root.compact && root.form !== "capsule"

        KitLabel {
            anchors.left: parent.left
            anchors.right: moment.left
            anchors.rightMargin: 8
            elide: Text.ElideRight
            font.weight: Font.Bold
            color: root.critical ? root.skin.alarm : root.skin.glow
            text: root.application
        }
        KitLabel {
            id: moment
            anchors.right: parent.right
            color: root.skin.dim
            text: root.aside
        }
    }
    Item {
        width: parent.width
        height: headline.implicitHeight

        KitLabel {
            id: headline
            width: parent.width - (origin.visible ? origin.width + 10 : 0)
            elide: Text.ElideRight
            font.pixelSize: 14
            font.weight: Font.Bold
            color: root.critical && root.compact ? root.skin.alarm : root.skin.ink
            text: root.latest?.summary ?? ""
        }
        KitLabel {
            id: origin
            anchors.right: parent.right
            anchors.baseline: headline.baseline
            visible: root.compact
            width: Math.min(implicitWidth, 130)
            elide: Text.ElideRight
            color: root.skin.dim
            text: `${root.application} · ${root.aside}`
        }
    }
    StyledText {
        visible: root.body !== ""
        width: parent.width
        wrapMode: Text.Wrap
        maximumLineCount: root.compact ? 1 : 2
        elide: Text.ElideRight
        textFormat: Text.StyledText
        font.family: Style.family
        font.pixelSize: 13
        color: Qt.tint(Style.barGround, Qt.alpha(root.skin.ink, 0.8))
        linkColor: root.skin.glow
        text: root.body
    }
    Flow {
        visible: root.actions.length > 0
        width: parent.width
        topPadding: root.compact ? 4 : 0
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
}
