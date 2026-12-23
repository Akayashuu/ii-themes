import QtQuick
import QtQuick.Layouts
import qs.modules.common
import qs.modules.kit.core
import qs.modules.kit.music

Item {
    id: root
    required property var player
    property list<real> visualizerPoints: []
    property real radius: 0
    readonly property bool barOnRight: Config.options.bar.vertical && Config.options.bar.bottom
    readonly property real hiddenByBar: Config.options.bar.vertical ? Math.max(0, Appearance.sizes.verticalBarWidth - Appearance.sizes.barHeight - Appearance.sizes.elevationMargin) : 0

    Layout.preferredHeight: scenery.dressed ? (scenery.item?.implicitHeight ?? 0) + 20 : implicitHeight

    Surface {
        id: scenery
        anchors.fill: parent
        anchors.leftMargin: root.barOnRight ? 0 : root.hiddenByBar
        anchors.rightMargin: root.barOnRight ? root.hiddenByBar : 0
        surface: "player"
        themed: Component {
            PlayerCard {
                player: root.player
                points: root.visualizerPoints
            }
        }
        original: Component {
            UpstreamPlayerControl {
                player: root.player
                visualizerPoints: root.visualizerPoints
                radius: root.radius
            }
        }
    }
}
