import QtQuick
import qs.modules.common
import qs.modules.kit.core

MouseArea {
    id: root
    property bool consumed: false

    implicitWidth: badge.implicitWidth
    implicitHeight: badge.implicitHeight
    hoverEnabled: !Config.options.bar.tooltips.clickToShow
    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
    pressAndHoldInterval: 550

    onPressed: consumed = false
    onPressAndHold: event => {
        if (event.button !== Qt.LeftButton || !Promethee.available || !Promethee.session)
            return;
        consumed = true;
        Promethee.stop();
    }
    onReleased: event => {
        if (consumed)
            return;
        if (!Promethee.available)
            Promethee.activate();
        else if (event.button === Qt.LeftButton)
            Promethee.toggle();
        else if (event.button === Qt.MiddleButton)
            Promethee.stop();
        else
            Promethee.showDashboard();
    }

    Slot {
        id: badge
        anchors.fill: parent
        name: "promethee.badge"
        fallback: Config.options.bar.vertical ? verticalBadge : horizontalBadge
        given: ({ pressed: root.pressed, holdDuration: root.pressAndHoldInterval })
    }

    KitPopup {
        hoverTarget: root
        slot: "promethee.popup"
        panel: Style.panoramic ? panorama : classic
    }

    Component {
        id: panorama
        PrometheeWorld {}
    }

    Component {
        id: classic
        PrometheePanel {}
    }

    Component {
        id: horizontalBadge
        PrometheeBadge {}
    }

    Component {
        id: verticalBadge
        PrometheeVerticalBadge {}
    }
}
