import QtQuick
import Quickshell
import qs.services
import qs.modules.common
import qs.modules.kit.core
import qs.modules.kit.viewfinder

UpstreamTargetRegion {
    id: root
    readonly property bool dressed: Surfaces.themed("capture")
    readonly property bool named: Config.options.regionSelector.targetRegions.showLabel

    showLabel: named && !dressed

    Loader {
        x: root.textPadding
        y: root.textPadding
        active: root.dressed && root.named
        sourceComponent: CaptureTag {
            lit: root.targeted
            picture: root.showIcon ? Quickshell.iconPath(AppSearch.guessIcon(root.text), "image-missing") : ""
            text: root.text
        }
    }
}
