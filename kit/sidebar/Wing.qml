import QtQuick
import qs.modules.common
import qs.modules.kit.core

Item {
    id: root
    default property alias content: front.data
    required property var vitals
    property var relief: [vitals.level]
    property alias leftward: plan.leftward
    property rect porthole: Qt.rect(0, 0, 0, 0)
    property real glimpse: 1
    readonly property alias plan: plan
    readonly property real radius: Appearance.rounding.screenRounding - Appearance.sizes.hyprlandGapsOut + 1
    readonly property rect view: ({ islands: Qt.rect(0, 0, width, plan.crown), capsule: porthole, strip: Qt.rect(plan.sheetX, 0, plan.sheetWidth, plan.crown) })[plan.form] ?? Qt.rect(0, 0, width, plan.crown)

    function surfaceAt(x) {
        return ground.item?.land?.surfaceAt(x) ?? 147;
    }

    WingPlan {
        id: plan
        width: root.width
        height: root.height
    }

    Loader {
        id: ground
        anchors.fill: parent
        sourceComponent: ({ islands, capsule, strip })[plan.form] ?? horizon
    }
    Item {
        id: front
        anchors.fill: parent
    }

    component Landscape: Panorama {
        id: landscape
        module: "sidebar"
        vitals: root.vitals
        relief: root.relief

        Loader {
            y: plan.railed ? plan.crown - height : Math.max(0, Math.min(52, landscape.height - height))
            width: parent.width
            height: 90
            active: !Style.panoramic
            sourceComponent: KitScene {
                module: "sidebar"
                vitals: root.vitals
            }
        }
    }

    Component {
        id: horizon
        Landscape {
            radius: root.radius
        }
    }
    Component {
        id: islands
        Item {
            readonly property var land: scenery.land

            Landscape {
                id: scenery
                width: parent.width
                height: plan.crown
                radius: Style.skin.radius
            }
            Rectangle {
                anchors.fill: scenery
                radius: Style.skin.radius
                color: "transparent"
                border.width: Math.max(1, Style.skin.border)
                border.color: Style.skin.edge
            }
        }
    }
    Component {
        id: capsule
        Item {
            readonly property var land: scenery.land

            Bezel {
                anchors.fill: parent
            }
            Rectangle {
                x: plan.margin
                y: plan.crown - 9
                width: parent.width - x * 2
                height: Style.pixelated ? 3 : 1
                color: Style.skin.edge
            }
            Landscape {
                id: scenery
                x: root.porthole.x
                y: root.porthole.y
                width: root.porthole.width
                height: root.porthole.height
                opacity: root.glimpse
                visible: height > 0 && opacity > 0
                radius: Style.skin.radius
            }
            Rectangle {
                anchors.fill: scenery
                visible: scenery.visible
                opacity: root.glimpse
                radius: Style.skin.radius
                color: "transparent"
                border.width: Math.max(1, Style.skin.border)
                border.color: Style.skin.edge
            }
        }
    }
    Component {
        id: strip
        Landscape {
            id: scenery
            radius: root.radius

            Rectangle {
                x: plan.sheetX
                y: plan.crown
                width: plan.sheetWidth
                height: parent.height - y
                color: Style.barGround
            }
        }
    }
}
