import QtQuick
import QtQuick.Layouts

Rectangle {
    id: root
    required property string hint
    property string aside: ""

    implicitHeight: row.implicitHeight + 20
    color: Style.band
    bottomLeftRadius: Style.radius
    bottomRightRadius: Style.radius
    border.width: Style.pixelated ? 1 : 0
    border.color: Style.line

    RowLayout {
        id: row
        anchors {
            fill: parent
            leftMargin: 14
            rightMargin: 14
        }
        spacing: 10

        KitLabel {
            Layout.fillWidth: true
            caps: true
            elide: Text.ElideRight
            text: root.hint
        }
        KitLabel {
            visible: text !== ""
            caps: true
            text: root.aside
        }
    }
}
