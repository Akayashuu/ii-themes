import QtQuick
import QtQuick.Layouts
import qs.modules.common
import qs.modules.ii.bar
import qs.modules.kit.core

GridLayout {
    id: root
    readonly property bool vertical: Config.options.bar.vertical

    layoutDirection: vertical ? Qt.LeftToRight : Qt.RightToLeft
    columns: vertical ? 1 : -1
    columnSpacing: 9
    rowSpacing: Style.dressed ? 6 : 12

    Repeater {
        model: Settings.values.bar.filter(name => Modules.widgetOf(name) !== "")
        delegate: Loader {
            id: entry
            required property string modelData
            readonly property url widget: Modules.widgetOf(modelData)
            Layout.fillWidth: root.vertical
            sourceComponent: Style.dressed ? root.vertical ? panelled : bare : root.vertical ? stacked : grouped

            Component {
                id: grouped
                BarGroup {
                    Loader {
                        Layout.alignment: Qt.AlignVCenter
                        source: entry.widget
                    }
                }
            }

            Component {
                id: bare
                Loader {
                    source: entry.widget
                }
            }

            Component {
                id: panelled
                Item {
                    implicitHeight: panel.implicitHeight

                    BarPanel {
                        id: panel
                        Loader {
                            width: parent.width
                            source: entry.widget
                        }
                    }
                }
            }

            Component {
                id: stacked
                ColumnLayout {
                    spacing: root.rowSpacing

                    Rectangle {
                        Layout.leftMargin: Appearance.sizes.baseBarHeight / 3
                        Layout.rightMargin: Appearance.sizes.baseBarHeight / 3
                        Layout.fillWidth: true
                        implicitHeight: 1
                        color: Appearance.colors.colOutlineVariant
                    }
                    Loader {
                        Layout.fillWidth: true
                        source: entry.widget
                    }
                }
            }
        }
    }
}
