import QtQuick
import Quickshell
import qs.modules.kit.wallpaper

Scope {
    UpstreamBackground {
        id: upstream
    }

    Instantiator {
        model: upstream.instances
        delegate: WallpaperSeat {
            required property var modelData
            window: modelData
        }
    }
}
