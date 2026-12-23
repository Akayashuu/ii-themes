import QtQuick
import qs.services
import qs.modules.common
import qs.modules.common.functions
import qs.modules.common.widgets

ThumbnailImage {
    id: root
    generateThumbnail: false
    thumbnailSizeName: Curator.printSize
    cache: false
    fillMode: Image.PreserveAspectCrop
    clip: true

    function reveal() {
        if (status !== Image.Error)
            return;
        source = "";
        source = thumbnailPath;
    }

    Connections {
        target: Wallpapers
        function onThumbnailGenerated(directory) {
            if (FileUtils.parentDirectory(root.sourcePath) === FileUtils.trimFileProtocol(directory))
                root.reveal();
        }
        function onThumbnailGeneratedFile(path) {
            if (Qt.resolvedUrl(root.sourcePath) === Qt.resolvedUrl(path))
                root.reveal();
        }
    }
}
