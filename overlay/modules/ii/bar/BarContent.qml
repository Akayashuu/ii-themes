import QtQuick
import qs.modules.kit.bar
import qs.modules.kit.core

Item {
    Surface {
        anchors.fill: parent
        dressed: Style.dressed
        themed: Component {
            LongBar {}
        }
        original: Component {
            UpstreamBarContent {}
        }
    }
}
