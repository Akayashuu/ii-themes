import QtQuick
import Quickshell
import Quickshell.Io
import qs.modules.common
import qs.services
import qs.modules.kit.core

Scope {
    readonly property bool themed: Settings.ready && Surfaces.themed("shell")

    onThemedChanged: {
        Outfit.worn = themed;
        if (!themed)
            wallpaperColours.reload();
    }

    FileView {
        id: wallpaperColours
        path: Directories.materialThemePath
        printErrors: false
        onLoaded: giveBack()

        function giveBack() {
            if (!Outfit.worn && text())
                MaterialThemeLoader.applyColors(text());
        }
    }
}
