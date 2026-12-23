import QtQuick
import qs.modules.kit.core

Item {
    property alias from: tile.from
    property alias to: tile.to

    BarTile {
        id: tile
        color: Style.barGround
        border.width: Style.skin.border
        border.color: Style.skin.edge
    }
}
