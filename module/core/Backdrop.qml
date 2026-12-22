import QtQuick

Slot {
    id: root
    required property var vitals
    property var relief: [vitals.level]
    property int stations: 1
    property var sleepers: [vitals.asleep]
    property string module: "machines"
    readonly property var land: shown
    readonly property string layout: ({ clock: "promethee", music: "crypto", sidebar: "promethee" })[module] ?? module

    name: "kit.backdrop"
    given: ({ vitals, relief, stations, sleepers, module: layout })
    onShownChanged: {
        if (shown?.subject !== undefined)
            shown.subject = Qt.binding(() => root.module);
    }
}
