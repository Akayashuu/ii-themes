import QtQuick
import QtQuick.Controls
import qs.modules.common.widgets
import qs.modules.kit.core

GridView {
    id: root
    required property var shortcuts
    readonly property int columns: Math.max(1, Math.floor(width / 460))
    readonly property var chosen: shortcuts[currentIndex] ?? null

    clip: true
    model: shortcuts
    cellWidth: Math.floor(width / columns)
    cellHeight: 40
    boundsBehavior: Flickable.StopAtBounds
    ScrollBar.vertical: StyledScrollBar {}

    onShortcutsChanged: currentIndex = 0

    function step(amount) {
        currentIndex = Math.max(0, Math.min(count - 1, currentIndex + amount));
    }

    delegate: ShortcutRow {
        required property int index
        required property var modelData
        width: root.cellWidth
        shortcut: modelData
        lit: GridView.isCurrentItem
        onEntered: root.currentIndex = index
    }

    KitLabel {
        anchors.centerIn: parent
        visible: root.count === 0
        color: Style.skin.dim
        text: Lang.tr("No shortcut by that name")
    }
}
