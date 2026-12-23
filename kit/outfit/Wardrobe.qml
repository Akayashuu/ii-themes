import QtQuick
import Quickshell
import qs.modules.kit.core

Scope {
    readonly property bool themed: Settings.ready && Surfaces.themed("shell")

    onThemedChanged: Outfit.worn = themed
}
