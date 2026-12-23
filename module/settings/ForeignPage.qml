import QtQuick
import qs.modules.kit.core

Loader {
    id: root
    readonly property Item canvas: item?.contentItem ?? null
    readonly property Item column: canvas ? Array.from(canvas.children).find(child => child.uniformCellSizes !== undefined) ?? null : null
    readonly property var sections: column ? Array.from(column.children).filter(child => child.title !== undefined && child.icon !== undefined) : []

    Binding {
        target: Outfit
        property: "narrow"
        value: root.width < 780
    }
    Binding {
        when: root.item !== null
        target: root.item
        property: "baseWidth"
        value: root.width - 36
    }
    Binding {
        when: root.column !== null
        target: root.column?.anchors ?? null
        property: "topMargin"
        value: 12
    }

    Item {
        parent: root.canvas ?? root
        z: -1

        Repeater {
            model: root.sections
            delegate: Slot {
                id: backing
                required property Item modelData
                required property int index
                x: root.column.x + modelData.x - 18
                y: root.column.y + modelData.y - 12
                width: modelData.width + 36
                height: modelData.height + 30 - Style.skin.gap
                name: "kit.plate"
                given: ({ place: index, hot: false, title: "" })
                fallback: Component {
                    Rectangle {
                        required property int place
                        required property bool hot
                        required property string title
                        color: Style.skin.plate
                        radius: Style.skin.radius
                        border.width: Style.skin.border
                        border.color: Style.skin.edge
                    }
                }
            }
        }
    }
}
