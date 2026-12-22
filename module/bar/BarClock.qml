import QtQuick
import qs.modules.common
import qs.modules.ii.bar
import qs.modules.kit.core
import qs.services

MouseArea {
    id: root
    readonly property date today: DateTime.clock.date
    implicitHeight: column.implicitHeight
    hoverEnabled: !Config.options.bar.tooltips.clickToShow

    Column {
        id: column
        width: parent.width
        spacing: 7

        Slot {
            width: parent.width
            name: "bar.clock"
            fallback: Component {
                Item {
                    implicitHeight: digits.implicitHeight

                    Column {
                        id: digits
                        width: parent.width
                        spacing: Style.pixelated ? 6 : 0

                        Repeater {
                            model: DateTime.time.split(/[: ]/)
                            delegate: BarFigure {
                                required property string modelData
                                required property int index
                                anchors.horizontalCenter: parent?.horizontalCenter
                                grain: index < 2 ? 4 : 2
                                color: index === 1 ? Style.skin.glow : Style.skin.ink
                                text: modelData.padStart(2, "0")
                            }
                        }
                    }
                }
            }
        }
        BarLabel {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.locale().toString(root.today, "ddd d").replace(".", "")
        }
    }

    ClockWidgetPopup {
        hoverTarget: root
    }
}
