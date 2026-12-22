import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import qs.modules.kit.core
import qs.services

KitBox {
    id: root
    required property var apps
    readonly property var shades: [Style.accent, Style.neutral, Style.faint]

    function shareOf(app) {
        return Promethee.trackedSeconds > 0 ? (app.seconds ?? 0) / Promethee.trackedSeconds : 0;
    }

    spacing: 10

    RowLayout {
        Layout.fillWidth: true

        KitLabel {
            Layout.fillWidth: true
            caps: true
            font.pixelSize: 10
            text: Translation.tr("Apps today")
        }
        KitLabel {
            font.weight: Font.DemiBold
            text: Promethee.hoursMinutes(Promethee.trackedSeconds)
        }
    }

    Row {
        id: shares
        Layout.fillWidth: true
        spacing: 2

        Repeater {
            model: root.apps
            delegate: Rectangle {
                required property var modelData
                required property int index
                width: Math.max(2, (shares.width - 2 * (root.apps.length - 1)) * root.shareOf(modelData))
                height: Style.pixelated ? 6 : 4
                radius: Style.pixelated ? 0 : 1
                color: root.shades[index] ?? Style.faint
            }
        }
    }

    Repeater {
        model: root.apps
        delegate: RowLayout {
            id: row
            required property var modelData
            readonly property bool live: modelData.app === (Promethee.window?.app ?? "")
            readonly property string duration: Promethee.hoursMinutes(modelData.seconds ?? 0)
            readonly property string iconSource: Quickshell.iconPath(AppSearch.guessIcon(modelData.app ?? ""), true)
            Layout.fillWidth: true
            spacing: 10

            Item {
                implicitWidth: 26
                implicitHeight: 26

                IconImage {
                    anchors.fill: parent
                    visible: row.iconSource !== ""
                    source: row.iconSource
                    implicitSize: 26
                }
                Rectangle {
                    anchors.fill: parent
                    visible: row.iconSource === ""
                    radius: Style.pixelated ? 0 : 7
                    color: Style.band

                    KitLabel {
                        anchors.centerIn: parent
                        font.pixelSize: 12
                        font.weight: Font.Bold
                        text: (row.modelData.app ?? "?").slice(0, 1).toUpperCase()
                    }
                }
                Rectangle {
                    anchors {
                        right: parent.right
                        bottom: parent.bottom
                        margins: -2
                    }
                    visible: row.live
                    width: 10
                    height: 10
                    radius: Style.pixelated ? 0 : 5
                    color: Style.positive
                    border.width: 2
                    border.color: Style.inset
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0

                KitLabel {
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                    font.weight: Font.Medium
                    text: row.modelData.app ?? ""
                }
                KitLabel {
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                    font.pixelSize: 11
                    color: row.live ? Style.positive : Style.muted
                    text: row.live ? Translation.tr("in focus · %1").arg(row.duration) : row.duration
                }
            }

            KitLabel {
                font.pixelSize: 12
                color: Style.muted
                text: Promethee.trackedSeconds > 0 ? `${Math.round(root.shareOf(row.modelData) * 100)} %` : ""
            }
        }
    }
}
