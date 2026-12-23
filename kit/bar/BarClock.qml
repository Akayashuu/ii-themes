import QtQuick
import qs.modules.common
import qs.modules.ii.bar
import qs.modules.kit.core
import qs.services

MouseArea {
    id: root
    readonly property date today: DateTime.clock.date
    readonly property bool vertical: Style.vertical

    implicitWidth: strip.implicitWidth
    implicitHeight: strip.implicitHeight
    hoverEnabled: !Config.options.bar.tooltips.clickToShow

    Grid {
        id: strip
        columns: root.vertical ? 1 : 2
        rowSpacing: 7
        columnSpacing: 12
        horizontalItemAlignment: Grid.AlignHCenter
        verticalItemAlignment: Grid.AlignVCenter

        Slot {
            width: root.vertical ? root.width : implicitWidth
            name: "bar.clock"
            fallback: Component {
                Item {
                    implicitWidth: digits.implicitWidth
                    implicitHeight: digits.implicitHeight

                    Grid {
                        id: digits
                        anchors.horizontalCenter: parent.horizontalCenter
                        columns: root.vertical ? 1 : count
                        rowSpacing: Style.pixelated ? 6 : 0
                        columnSpacing: 6
                        horizontalItemAlignment: Grid.AlignHCenter
                        verticalItemAlignment: Grid.AlignBottom
                        readonly property int count: model.length
                        readonly property var model: DateTime.time.split(/[: ]/)

                        Repeater {
                            model: digits.model
                            delegate: BarFigure {
                                required property string modelData
                                required property int index
                                grain: index > 1 ? 2 : root.vertical ? 4 : 3
                                color: index === 1 ? Style.skin.glow : Style.skin.ink
                                text: modelData.padStart(2, "0")
                            }
                        }
                    }
                }
            }
        }
        BarLabel {
            text: Lang.date(root.today, "ddd d").replace(".", "")
        }
    }

    ClockWidgetPopup {
        hoverTarget: root
    }
}
