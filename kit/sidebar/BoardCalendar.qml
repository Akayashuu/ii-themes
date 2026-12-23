import QtQuick
import qs.modules.kit.clock
import qs.modules.kit.controls
import qs.modules.kit.core

Item {
    id: root
    property int offset: 0
    readonly property date shown: new Date(Number(Clock.today.slice(0, 4)), Number(Clock.today.slice(5, 7)) - 1 + offset, 1)

    function handle(event) {
        if (event.key !== Qt.Key_PageDown && event.key !== Qt.Key_PageUp)
            return false;
        offset += event.key === Qt.Key_PageDown ? 1 : -1;
        return true;
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.NoButton
        onWheel: event => root.offset += event.angleDelta.y > 0 ? -1 : 1
    }

    KitButton {
        implicitHeight: 24
        icon: "chevron_left"
        onClicked: root.offset--
    }
    KitButton {
        anchors.horizontalCenter: parent.horizontalCenter
        implicitHeight: 24
        quiet: true
        text: Clock.capitalised(Lang.date(root.shown, "MMMM yyyy"))
        hint: root.offset === 0 ? "" : Lang.tr("Back to today")
        onClicked: root.offset = 0
    }
    KitButton {
        anchors.right: parent.right
        implicitHeight: 24
        icon: "chevron_right"
        onClicked: root.offset++
    }

    ClockCalendar {
        y: 32
        width: parent.width
        rowHeight: 20
        curve: Style.skin.radius / 2
        weeks: Clock.monthOf(Qt.formatDate(root.shown, "yyyy-MM-dd"), Clock.today)
    }
}
