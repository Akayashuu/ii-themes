import QtQuick
import QtQuick.Layouts
import qs.modules.common
import "../../ii/onScreenKeyboard/layouts.js" as Layouts

ColumnLayout {
    id: root
    readonly property var chosen: Layouts.byName[Config.options.osk.layout]
    readonly property var rows: chosen?.keys ?? Layouts.byName[Layouts.defaultLayout].keys.map(row => row.map(Legends.labelled))

    signal struck()

    spacing: 5

    Repeater {
        model: root.rows
        delegate: RowLayout {
            id: row
            required property var modelData
            spacing: 5

            Repeater {
                model: row.modelData
                delegate: PadKey {
                    required property var modelData
                    keyData: modelData
                    onStruck: root.struck()
                }
            }
        }
    }
}
