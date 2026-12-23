import QtQuick
import qs.modules.kit.core
import qs.modules.kit.indicators

Item {
    id: root
    required property real value
    required property string icon
    required property string name
    property bool rotateIcon: false
    property bool scaleIcon: false
    property real from: 0
    property real to: 1

    implicitWidth: panel.implicitWidth
    implicitHeight: panel.implicitHeight

    Surface {
        id: panel
        surface: "indicators"
        themed: Component {
            Indicator {
                value: root.value
                icon: root.icon
                name: root.name
                from: root.from
                to: root.to
            }
        }
        original: Component {
            UpstreamOsdValueIndicator {
                value: root.value
                icon: root.icon
                name: root.name
                rotateIcon: root.rotateIcon
                scaleIcon: root.scaleIcon
                from: root.from
                to: root.to
            }
        }
    }
}
