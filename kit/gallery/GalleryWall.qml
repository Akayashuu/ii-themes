import QtQuick
import qs.services
import qs.modules.common.widgets
import qs.modules.kit.core

GridView {
    id: root
    readonly property int columns: Math.max(1, Math.floor(width / 212))

    cellWidth: Math.floor(width / columns)
    cellHeight: Math.round(cellWidth * 0.76)
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    keyNavigationWraps: false
    highlightMoveDuration: Style.animated ? 120 : 0
    model: Wallpapers.folderModel
    onModelChanged: currentIndex = 0
    Component.onCompleted: Curator.develop()

    function step(places) {
        currentIndex = Math.max(0, Math.min(count - 1, currentIndex + places));
    }

    function choose() {
        const path = Wallpapers.folderModel.get(currentIndex, "filePath");
        if (path)
            Curator.hang(path);
    }

    Connections {
        target: Wallpapers
        function onDirectoryChanged() {
            root.currentIndex = 0;
            Curator.develop();
        }
    }

    delegate: GalleryCard {
        width: root.cellWidth
        height: root.cellHeight
        held: GridView.isCurrentItem
        onReached: root.currentIndex = index
    }

    KitLabel {
        parent: root
        anchors.centerIn: parent
        visible: root.count === 0
        color: Style.skin.dim
        text: Wallpapers.searchQuery === "" ? Lang.tr("No picture in this folder") : Lang.tr("Nothing by that name here")
    }
}
