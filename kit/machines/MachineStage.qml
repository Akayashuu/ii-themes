import QtQuick
import Quickshell.Widgets
import qs.modules.kit.core

ClippingRectangle {
    id: root
    default property Component world
    property real gap: 0
    readonly property bool stacked: Settings.values.layout === "rows"
    property var crew: []
    readonly property var mood: ({
        awake: crew.some(machine => machine.vitals.awake),
        asleep: crew.length > 0 && crew.every(machine => machine.vitals.asleep),
        stormy: crew.some(machine => machine.vitals.stormy),
        level: average("level"),
        agitation: average("agitation")
    })

    implicitWidth: worlds.implicitWidth
    implicitHeight: worlds.implicitHeight
    color: Style.card

    function average(vital) {
        return crew.reduce((total, machine) => total + machine.vitals[vital], 0) / Math.max(1, crew.length);
    }

    function enlist(machine, place) {
        const next = crew.slice();
        next[place] = machine;
        crew = next.filter(member => member);
    }

    Backdrop {
        visible: !root.stacked
        anchors.fill: parent
        vitals: root.mood
        relief: root.crew.map(machine => machine.vitals.level)
        sleepers: root.crew.map(machine => machine.vitals.asleep)
        stations: Math.max(1, root.crew.length)
    }

    Grid {
        id: worlds
        columns: root.stacked ? 1 : Math.max(1, Settings.values.machines.length)
        spacing: root.gap

        Repeater {
            model: Settings.values.machines
            delegate: Slot {
                id: station
                required property var modelData
                required property int index
                name: "machines.world"
                fallback: root.world
                given: ({ machine: source, place: index })

                Machine {
                    id: source
                    spec: station.modelData
                }

                Backdrop {
                    z: -1
                    visible: root.stacked
                    anchors.fill: parent
                    vitals: source.vitals
                }

                Shade {
                    visible: Style.panoramic && !root.stacked && source.vitals.asleep && !root.mood.asleep
                    anchors.fill: parent
                    first: station.index === 0
                    last: station.index === root.crew.length - 1
                }

                Component.onCompleted: root.enlist(source, index)
            }
        }
    }

    Rectangle {
        visible: Settings.invalid
        width: parent.width
        height: 26
        color: Style.alert

        KitLabel {
            anchors.centerIn: parent
            font.pixelSize: 11
            color: "#ffffff"
            text: Lang.tr("config.json is invalid, previous settings kept")
        }
    }
}
