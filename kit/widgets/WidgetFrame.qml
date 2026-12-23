import QtQuick
import qs.modules.kit.core
import qs.modules.kit.wallpaper

Item {
    id: root
    required property bool hollow
    required property real crest

    Loader {
        anchors.fill: parent
        sourceComponent: ({ islands, capsule, strip })[Style.panelForm] ?? horizon
    }

    component Island: Rectangle {
        radius: Style.skin.radius
        color: Style.barGround
        border.width: Math.max(1, Style.skin.border)
        border.color: Style.skin.edge
    }

    Component {
        id: horizon
        Item {
            Rectangle {
                anchors.fill: parent
                visible: !root.hollow
                radius: Style.pixelated ? 0 : Style.skin.radius
                color: Style.barGround
            }
            Strand {
                width: parent.width
                height: root.crest
                grain: 3
                footing: 10
                vitals: Climate.vitals
            }
        }
    }
    Component {
        id: islands
        Item {
            Island {
                width: parent.width
                height: root.crest - 6
            }
            Island {
                visible: !root.hollow
                y: root.crest
                width: parent.width
                height: parent.height - y
            }
        }
    }
    Component {
        id: capsule
        Item {
            Bezel {
                width: parent.width
                height: root.hollow ? root.crest : parent.height
            }
        }
    }
    Component {
        id: strip
        Item {
            Rectangle {
                width: parent.width
                height: root.hollow ? root.crest : parent.height
                color: Style.barGround
            }
            Rectangle {
                width: parent.width
                height: 3
                color: Style.skin.glow
            }
        }
    }
}
