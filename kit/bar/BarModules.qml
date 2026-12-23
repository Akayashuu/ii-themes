import QtQuick
import QtQuick.Layouts
import Quickshell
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
        model: ScriptModel {
            values: Plugs.into("bar")
        }
        delegate: Loader {
            id: berth
            required property string modelData
            Layout.fillWidth: root.vertical
            sourceComponent: Style.dressed ? root.vertical ? panelled : bare : root.vertical ? stacked : grouped

            Component {
                id: grouped
                BarGroup {
                    Plug {
                        Layout.alignment: Qt.AlignVCenter
                        module: berth.modelData
                        outlet: "bar"
                    }
                }
            }

            Component {
                id: bare
                Plug {
                    module: berth.modelData
                    outlet: "bar"
                }
            }

            Component {
                id: panelled
                Item {
                    implicitHeight: panel.implicitHeight

                    BarPanel {
                        id: panel
                        Plug {
                            width: parent.width
                            module: berth.modelData
                            outlet: "bar"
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
                    Plug {
                        Layout.fillWidth: true
                        module: berth.modelData
                        outlet: "bar"
                    }
                }
            }
        }
    }
}
