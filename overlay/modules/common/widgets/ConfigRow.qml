import QtQuick
import QtQuick.Layouts
import qs.modules.kit.settings

GridLayout {
    property bool uniform: false
    property real spacing: 4
    readonly property int switches: Array.from(children).filter(child => child.buttonIcon !== undefined).length
    readonly property int counters: Array.from(children).filter(child => child.stepSize !== undefined).length
    columns: Outfit.narrow && (uniform || switches > 1 || counters > 1) ? 1 : -1
    columnSpacing: spacing
    rowSpacing: spacing
    uniformCellWidths: uniform
}
