import QtQuick
import qs.modules.common
import qs.modules.ii.bar
import qs.modules.kit.core

Slot {
    id: root
    property bool borderless: Config.options.bar.borderless
    name: "bar.clock"
    fallback: Component {
        UpstreamVerticalClockWidget {
            borderless: root.borderless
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
