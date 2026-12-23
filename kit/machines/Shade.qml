import QtQuick
import qs.modules.kit.core

Rectangle {
    id: root
    property bool first: true
    property bool last: true
    readonly property color dusk: Style.skin.dusk

    gradient: Gradient {
        orientation: Gradient.Horizontal

        GradientStop { position: 0; color: root.first ? root.dusk : Qt.alpha(root.dusk, 0) }
        GradientStop { position: 0.18; color: root.dusk }
        GradientStop { position: 0.82; color: root.dusk }
        GradientStop { position: 1; color: root.last ? root.dusk : Qt.alpha(root.dusk, 0) }
    }
}
