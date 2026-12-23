import QtQuick
import Quickshell
import qs.modules.common.functions
import qs.modules.kit.controls
import qs.modules.kit.core

Item {
    id: root
    property string picture: ""
    property string icon: ""
    property string summary: ""
    readonly property string source: existing(Foreign.picture(picture)) || (icon ? Quickshell.iconPath(icon, true) : "")
    readonly property bool drawn: image.status === Image.Ready

    function existing(source) {
        const name = source.match(/^image:\/\/icon\/([^?]+)/)?.[1];
        return name ? Quickshell.iconPath(decodeURIComponent(name), true) : source;
    }

    implicitWidth: 24
    implicitHeight: 24

    Slab {
        anchors.fill: parent
        visible: !root.drawn
        raised: false
        color: Style.skin.glow
    }
    KitIcon {
        anchors.centerIn: parent
        visible: !root.drawn
        name: NotificationUtils.findSuitableMaterialSymbol(root.summary)
        iconSize: Math.round(root.width * 0.66)
        color: Style.skin.facing(Style.skin.glow)
    }
    Image {
        id: image
        anchors.fill: parent
        source: root.source
        sourceSize.width: 64
        sourceSize.height: 64
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
    }
}
