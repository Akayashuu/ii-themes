import QtQuick
import qs.modules.kit.core

Realm {
    id: root
    readonly property int seam: 6
    readonly property var options: atlas.options
    readonly property real cellWidth: Math.min(atlas.cell.width, (width - 120) / options.columns - seam)
    readonly property real cellHeight: cellWidth / aspect

    unfolding: 1
    berth: place => ({
            x: board.x + board.depth + columnOf(place) * (cellWidth + seam),
            y: board.y + board.depth + rowOf(place) * (cellHeight + seam),
            width: cellWidth,
            height: cellHeight,
            depth: 1
        })

    function columnOf(place) {
        const column = (place - 1) % options.columns;
        return options.orderRightLeft ? options.columns - column - 1 : column;
    }

    function rowOf(place) {
        const row = Math.floor((place - 1) / options.columns) % options.rows;
        return options.orderBottomUp ? options.rows - row - 1 : row;
    }

    Bezel {
        id: board
        x: Math.round((root.width - width) / 2)
        y: Math.max(100, root.atlas.lift + 6)
        visible: !root.searching
        width: root.options.columns * (root.cellWidth + root.seam) - root.seam + depth * 2
        height: root.options.rows * (root.cellHeight + root.seam) - root.seam + depth * 2

        Vista {
            x: board.depth
            y: board.depth
            width: board.width - board.depth * 2
            height: board.height - board.depth * 2
        }
    }

    casing: Component {
        Item {
            id: pane
            required property var spot

            Rectangle {
                anchors.fill: parent
                color: Style.barGround
                opacity: pane.spot.current || pane.spot.coveted ? 0 : pane.spot.hovered ? 0.12 : 0.42
            }
            AtlasNumber {
                spot: pane.spot
            }
            AtlasRing {
                anchors.fill: parent
                visible: pane.spot.current || pane.spot.coveted
            }
        }
    }

    cover: Component {
        Item {
            required property var spot

            AtlasTag {
                visible: parent.spot.settled
                place: parent.spot.place
                current: parent.spot.current
            }
        }
    }
}
