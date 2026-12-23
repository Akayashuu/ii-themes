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

    WingPlan {
        id: plan
        width: root.width
        height: root.height
    }

    MouseArea {
        width: parent.width
        height: plan.crown
        onClicked: root.dismiss()
    }

    WingHeading {
        plan: plan
        opacity: root.travel
        reserved: plan.terse ? 150 : 36
        status: root.status
        title: root.title
    }

    WingTools {
        plan: plan
        opacity: root.travel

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
            text: plan.railed ? "" : Lang.tr("Back")
            hint: plan.railed ? Lang.tr("Back") : Lang.tr("Esc")
            onClicked: root.dismiss()
        }
    }

    StyledFlickable {
        x: plan.desk.x + (1 - root.travel) * 48
        y: plan.desk.y
        width: plan.desk.width
        height: plan.desk.height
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
