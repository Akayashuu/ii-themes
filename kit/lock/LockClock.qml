import QtQuick
import qs.services
import qs.modules.kit.core

Column {
    id: root
    property int grain: 16
    property bool leaning: false
    property color color: Style.skin.sky
    property color shade: Style.skin.skyShade
    readonly property int digits: DateTime.time.length
    readonly property date now: DateTime.clock.date
    readonly property string today: `${Lang.date(now, "dddd")} ${Lang.date(now, "MMMM d")}`
    spacing: grain

    function place(item) {
        return leaning ? 0 : Math.round((width - item.width) / 2);
    }

    PixelText {
        x: root.place(this)
        visible: Style.pixelated
        pixelSize: root.grain
        text: DateTime.time
        color: root.color
        shade: root.shade
    }
    KitLabel {
        x: root.place(this)
        visible: !Style.pixelated
        font.pixelSize: root.grain * 9
        font.weight: Font.DemiBold
        color: root.color
        text: DateTime.time
    }

    PixelText {
        x: root.place(this)
        visible: Style.pixelated && PixelFont.covers(root.today)
        pixelSize: Math.max(2, Math.round(root.grain / 5))
        text: root.today
        color: root.color
        shade: root.shade
    }
    KitLabel {
        x: root.place(this)
        visible: !Style.pixelated || !PixelFont.covers(root.today)
        font.pixelSize: root.grain + 6
        color: root.color
        text: root.today
    }
}
