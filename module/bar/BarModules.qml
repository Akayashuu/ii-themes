import QtQuick
import QtQuick.Layouts
import qs.modules.common
import qs.modules.ii.bar
import qs.modules.kit.core
import qs.modules.kit.crypto
import qs.modules.kit.promethee

GridLayout {
    id: root
    readonly property bool vertical: Config.options.bar.vertical
    readonly property var registry: ({
        promethee: prometheeWidget,
        crypto: cryptoWidget
    })

    layoutDirection: vertical ? Qt.LeftToRight : Qt.RightToLeft
    columns: vertical ? 1 : -1
    columnSpacing: 9
    rowSpacing: Style.dressed ? 6 : 12

    Repeater {
        model: Settings.values.bar.filter(name => root.registry[name])
        delegate: Loader {
            id: entry
            required property string modelData
            readonly property Component widget: root.registry[modelData]
            Layout.fillWidth: root.vertical
            sourceComponent: Style.dressed ? panelled : root.vertical ? stacked : grouped

            Component {
                id: grouped
                BarGroup {
                    Loader {
                        Layout.alignment: Qt.AlignVCenter
                        sourceComponent: entry.widget
                    }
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
                            sourceComponent: entry.widget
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
                        sourceComponent: entry.widget
                    }
                }
            }
        }
    }

    Component {
        id: prometheeWidget
        PrometheeWidget {}
    }

    Component {
        id: cryptoWidget
        CryptoWidget {}
    }
}
