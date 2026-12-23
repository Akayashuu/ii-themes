import QtQuick
import qs.modules.common
import qs.modules.kit.core
import qs.modules.kit.viewfinder

Item {
    id: root
    required property real regionX
    required property real regionY
    required property real regionWidth
    required property real regionHeight
    required property real mouseX
    required property real mouseY
    required property color color
    required property color overlayColor
    property bool showAimLines: Config.options.regionSelector.rect.showAimLines
    property bool breathingBorderOnly: false

    Surface {
        anchors.fill: parent
        surface: "capture"
        themed: Component {
            Viewfinder {
                region: Qt.rect(root.regionX, root.regionY, root.regionWidth, root.regionHeight)
                aim: Qt.point(root.mouseX, root.mouseY)
                shadow: root.overlayColor
                aimed: root.showAimLines
                taken: root.breathingBorderOnly
            }
        }
        original: Component {
            UpstreamRectCornersSelectionDetails {
                regionX: root.regionX
                regionY: root.regionY
                regionWidth: root.regionWidth
                regionHeight: root.regionHeight
                mouseX: root.mouseX
                mouseY: root.mouseY
                color: root.color
                overlayColor: root.overlayColor
                showAimLines: root.showAimLines
                breathingBorderOnly: root.breathingBorderOnly
            }
        }
    }
}
