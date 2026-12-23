import QtQuick
import qs.modules.kit.core
import qs.modules.kit.gallery

FocusScope {
    focus: true

    Surface {
        anchors.fill: parent
        focus: true
        surface: "gallery"
        themed: Component {
            GalleryStage {}
        }
        original: Component {
            UpstreamWallpaperSelectorContent {}
        }
    }
}
