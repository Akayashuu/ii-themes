import QtQuick
import Quickshell
import qs.services
import qs.modules.common
import qs.modules.kit.core

Scope {
    id: root

    function show() {
        if (Config.ready && Settings.values.wallpaper !== "ii")
            Settings.save({ wallpaper: "ii" });
    }

    Connections {
        target: Wallpapers
        function onChanged() {
            root.show();
        }
    }
    Connections {
        target: Config.options.background
        function onWallpaperPathChanged() {
            root.show();
        }
    }
}
