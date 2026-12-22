import QtQuick
import qs.modules.common
import qs.modules.ii.bar
import qs.modules.kit.core
import qs.services

MouseArea {
    id: root
    readonly property var gauges: [
        { label: "RAM", ratio: ResourceUsage.memoryUsedPercentage, limit: Config.options.bar.resources.memoryWarningThreshold },
        { label: "SWP", ratio: ResourceUsage.swapUsedPercentage, limit: Config.options.bar.resources.swapWarningThreshold },
        { label: "CPU", ratio: ResourceUsage.cpuUsage, limit: Config.options.bar.resources.cpuWarningThreshold }
    ]

    implicitHeight: column.implicitHeight
    hoverEnabled: !Config.options.bar.tooltips.clickToShow

    Column {
        id: column
        anchors.horizontalCenter: parent.horizontalCenter
        width: parent.width - 5
        spacing: 7

        Repeater {
            model: root.gauges.length
            delegate: Item {
                id: gauge
                required property int index
                readonly property var reading: root.gauges[index]
                readonly property int percent: Math.round(reading.ratio * 100)
                readonly property bool critical: percent >= reading.limit
                readonly property color ink: critical ? Style.skin.alarm : Style.skin.ink
                width: column.width
                height: 24

                BarLabel {
                    anchors.baseline: value.baseline
                    font.pixelSize: 11
                    color: gauge.critical ? Style.skin.alarm : Style.barSoft
                    text: gauge.reading.label
                }
                BarLabel {
                    id: value
                    anchors.right: parent.right
                    y: -2
                    font.pixelSize: gauge.percent > 99 ? 12 : 15
                    font.weight: Font.Bold
                    color: gauge.ink
                    text: gauge.percent
                }
                BarGauge {
                    y: parent.height - height
                    width: parent.width
                    ratio: gauge.reading.ratio
                    ink: gauge.critical ? Style.skin.alarm : Style.skin.glow
                }
            }
        }
    }

    ResourcesPopup {
        hoverTarget: root
    }
}
