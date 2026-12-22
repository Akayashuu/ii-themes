import QtQuick

Slot {
    id: root
    required property var vitals
    property var relief: [vitals.level]
    property int stations: 1
    property var sleepers: [vitals.asleep]
    property string module: "machines"
    readonly property var land: shown

    name: "kit.backdrop"
    given: ({ vitals, relief, stations, sleepers, module })
}
