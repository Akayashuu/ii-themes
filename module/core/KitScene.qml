import QtQuick
import QtQuick.Layouts

Slot {
    id: root
    required property string module
    required property var vitals
    property string borrowed: ""

    Layout.fillWidth: true
    Layout.preferredHeight: 78
    visible: overridden || Style.pixelated
    name: `${module}.scene`
    fallback: Style.pixelated ? Style.sceneOf(borrowed) ?? Style.scene : null
    given: ({ vitals })
}
