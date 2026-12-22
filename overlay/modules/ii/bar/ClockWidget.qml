import QtQuick
import qs.modules.common
import qs.modules.kit.core

Slot {
    id: root
    property bool borderless: Config.options.bar.borderless
    property bool showDate: Config.options.bar.verbose
    name: "bar.clock"
    fallback: Component {
        UpstreamClockWidget {
            borderless: root.borderless
            showDate: root.showDate
        }
    }

    MouseArea {
        id: hover
        anchors.fill: parent
        visible: root.overridden
        hoverEnabled: !Config.options.bar.tooltips.clickToShow

        ClockWidgetPopup {
            hoverTarget: hover
        }
    }
}
