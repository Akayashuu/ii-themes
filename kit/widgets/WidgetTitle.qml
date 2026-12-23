import QtQuick
import qs.modules.kit.controls
import qs.modules.kit.core

Item {
    id: root
    required property var widget
    readonly property bool marquee: Style.panelForm === "capsule"
    readonly property color face: marquee ? Style.skin.facing(Style.skin.glow) : Style.skin.ink
    readonly property int band: Style.panelForm === "islands" ? height - 6 : height

    component Chip: Rectangle {
        visible: Style.panelForm === "horizon"
        y: Math.round((root.band - height) / 2)
        height: 28
        radius: Style.pixelated ? 0 : 14
        color: Qt.alpha(Style.barGround, 0.82)
    }
    component Key: KitButton {
        width: 28
        height: 28
        quiet: true
    }

    Rectangle {
        visible: root.marquee
        x: 6
        y: 6
        width: keys.x - x - 6
        height: root.band - 10
        radius: Style.pixelated ? 0 : 12
        color: Style.skin.glow
    }
    Chip {
        x: 6
        width: caption.x + Math.min(caption.width, caption.implicitWidth) + 4
    }
    Chip {
        x: keys.x - 2
        width: keys.width + 4
    }
    KitIcon {
        id: emblem
        x: 14
        anchors.verticalCenter: caption.verticalCenter
        name: root.widget.materialSymbol
        iconSize: 18
        color: root.marquee ? root.face : Style.skin.glow
    }
    KitLabel {
        id: caption
        anchors.left: emblem.right
        anchors.leftMargin: 8
        anchors.right: keys.left
        anchors.rightMargin: 12
        y: Math.round((root.band - height) / 2)
        elide: Text.ElideRight
        font.pixelSize: 14
        font.weight: Font.Bold
        color: root.face
        text: WidgetNames.known[root.widget.identifier] ?? root.widget.title
    }

    Row {
        id: keys
        anchors.right: parent.right
        anchors.rightMargin: 8
        y: Math.round((root.band - height) / 2)
        spacing: 2

        Key {
            visible: root.widget.showCenterButton
            icon: "recenter"
            hint: Lang.tr("Center")
            onClicked: root.widget.center()
        }
        Key {
            visible: root.widget.pinned && root.widget.showClickabilityButton
            icon: "mouse"
            hint: Lang.tr("Clickable when pinned")
            lit: !root.widget.clickthrough
            onClicked: root.widget.toggleClickthrough()
        }
        Key {
            icon: "keep"
            hint: Lang.tr("Pin")
            lit: root.widget.pinned
            onClicked: root.widget.togglePinned()
        }
        Key {
            icon: "close"
            hint: Lang.tr("Close")
            onClicked: root.widget.close()
        }
    }
}
