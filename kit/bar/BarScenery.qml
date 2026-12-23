import QtQuick
import qs.modules.kit.core
import qs.modules.kit.wallpaper

Item {
    id: root
    required property list<var> clusters
    property int aisle: 6
    readonly property var windows: [0, 1].map(index => {
        const from = clusters[index].to + aisle;
        return { y: from, height: Math.max(0, clusters[index + 1].from - aisle - from) };
    })

    Loader {
        anchors.fill: parent
        sourceComponent: Style.vertical ? shaft : ribbon

        Component {
            id: shaft
            Slot {
                name: "bar.world"
                fallback: BarEmbers {}
                given: ({ vitals: Climate.vitals, windows: root.windows })
            }
        }
        Component {
            id: ribbon
            Strand {
                vitals: Climate.vitals
            }
        }
    }
}
