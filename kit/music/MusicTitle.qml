import QtQuick
import qs.modules.kit.core

Item {
    id: root
    property string text: Music.available ? Music.title : Lang.tr("Nothing playing")
    property int pixelSize: 3
    property color color: Style.skin.sky
    property color shade: Style.skin.skyShade
    readonly property bool spelled: PixelFont.covers(text)
    readonly property bool scrolling: spelled && ticker.implicitWidth > width
    readonly property int loop: ticker.implicitWidth + pixelSize * 16
    property int shift: 0

    implicitHeight: pixelSize * 9
    clip: true
    onTextChanged: shift = 0

    PixelText {
        id: ticker
        x: root.scrolling ? -Math.max(0, root.shift - root.pixelSize * 16) : 0
        visible: root.spelled
        text: root.text
        pixelSize: root.pixelSize
        color: root.color
        shade: root.shade
    }
    PixelText {
        x: ticker.x + root.loop
        visible: root.scrolling
        text: root.text
        pixelSize: root.pixelSize
        color: root.color
        shade: root.shade
    }
    KitLabel {
        width: parent.width
        anchors.verticalCenter: parent.verticalCenter
        visible: !root.spelled
        elide: Text.ElideRight
        font.pixelSize: root.pixelSize * 6
        font.weight: Font.Bold
        color: root.color
        style: Text.Raised
        styleColor: root.shade
        text: root.text
    }

    Timer {
        running: root.visible && root.scrolling && Style.animated
        interval: 45
        repeat: true
        onTriggered: root.shift = root.shift >= root.loop + root.pixelSize * 15 ? root.pixelSize * 16 : root.shift + root.pixelSize
    }
}
