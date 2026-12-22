import QtQuick
import qs.modules.kit.bar
import qs.modules.kit.core

Item {
    Loader {
        anchors.fill: parent
        sourceComponent: Style.dressed ? themed : original
    }

    Component {
        id: themed
        KitBar {}
    }

    Component {
        id: original
        UpstreamVerticalBarContent {}
    }
}
