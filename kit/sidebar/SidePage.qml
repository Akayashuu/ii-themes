import QtQuick
import Quickshell
import qs
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.kit.controls
import qs.modules.kit.core

FocusScope {
    id: root
    default property alias content: stack.data
    property bool show: false
    property string title: ""
    property string status: ""
    property string program: ""
    property real travel: show ? 1 : 0
    readonly property var skin: Style.skin
    readonly property int skyline: Style.panoramic ? skin.clearing : 142

    signal dismiss()

    visible: show || travel > 0
    enabled: show
    Keys.onEscapePressed: dismiss()

    Behavior on travel {
        enabled: Style.animated
        NumberAnimation {
            duration: 240
            easing.type: Easing.OutCubic
        }
    }

    MouseArea {
        width: parent.width
        height: root.skyline
        onClicked: root.dismiss()
    }

    PixelText {
        x: 18
        y: 20
        opacity: root.travel
        text: root.status
        color: root.skin.sky
        shade: root.skin.skyShade
    }
    PixelText {
        x: 18
        y: 46
        opacity: root.travel
        pixelSize: 4
        text: root.title
        color: root.skin.sky
        shade: root.skin.skyShade
    }

    Row {
        anchors.right: parent.right
        anchors.rightMargin: 14
        y: 14
        opacity: root.travel
        spacing: 6

        KitButton {
            visible: root.program !== ""
            icon: "settings"
            hint: Lang.tr("Open the full settings")
            onClicked: {
                Quickshell.execDetached(["bash", "-c", root.program]);
                GlobalStates.sidebarRightOpen = false;
            }
        }
        KitButton {
            icon: "chevron_left"
            text: Lang.tr("Back")
            hint: Lang.tr("Esc")
            onClicked: root.dismiss()
        }
    }

    StyledFlickable {
        x: 12 + (1 - root.travel) * 48
        y: root.skyline
        width: parent.width - 24
        height: parent.height - y - 12
        opacity: root.travel
        clip: true
        contentHeight: stack.implicitHeight

        Column {
            id: stack
            width: parent.width
            spacing: root.skin.gap
        }
    }
}
