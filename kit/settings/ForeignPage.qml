import QtQuick
import qs.modules.kit.core
import qs.modules.kit.outfit

Loader {
    id: root
    readonly property int pad: 24
    readonly property Item canvas: item?.contentItem ?? null
    readonly property Item column: canvas ? Array.from(canvas.children).find(child => child.uniformCellSizes !== undefined) ?? null : null
    readonly property var sections: column ? Array.from(column.children).filter(child => child.title !== undefined && child.icon !== undefined) : []

    Binding {
        target: Outfit
        property: "narrow"
        value: root.width < 860
    }
    Binding {
        when: root.item !== null
        target: root.item
        property: "baseWidth"
        value: root.width - 56 - root.pad * 2
    }
    Binding {
        when: root.column !== null
        target: root.column?.anchors ?? null
        property: "topMargin"
        value: 40
    }
    Binding {
        when: root.column !== null
        target: root.column
        property: "spacing"
        value: 56
    }
    Instantiator {
        model: root.sections
        delegate: Binding {
            required property Item modelData
            target: modelData
            property: "spacing"
            value: 14
        }
    }

    Item {
        parent: root.canvas ?? root
        z: -1

        Repeater {
            model: root.sections
            delegate: Panel {
                required property Item modelData
                x: root.column.x + modelData.x - root.pad
                y: root.column.y + modelData.y - 20
                width: modelData.width + root.pad * 2
                height: modelData.height + 40
            }
        }
    }
}
