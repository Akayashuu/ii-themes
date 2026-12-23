import QtQuick
import QtQuick.Layouts

Slot {
    id: root
    required property string module
    required property var vitals
    property string borrowed: ""

    Layout.fillWidth: true
    Layout.preferredHeight: 78
    visible: shown !== null
    name: `${module}.scene`
    fallback: Style.scene ? Themes.sceneOf(borrowed) ?? Style.scene : null
    given: ({ vitals })
}
