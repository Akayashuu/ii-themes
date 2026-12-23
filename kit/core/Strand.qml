import QtQuick

Item {
    id: root
    required property var vitals
    property int grain: 2
    property int footing: 8
    readonly property real zoom: grain / 3
    readonly property int beach: 240
    readonly property int concealed: Math.max(0, Math.floor(beach + footing / zoom - height / zoom))

    clip: true

    Slot {
        width: Math.ceil(root.width / root.zoom)
        height: root.beach + 60
        y: root.height - Math.round((root.beach + root.footing / root.zoom) * root.zoom)
        scale: root.zoom
        transformOrigin: Item.TopLeft
        name: "kit.strand"
        given: ({ vitals: root.vitals, horizon: root.beach })
        fallback: Component {
            Backdrop {
                id: shore
                required property real horizon
                module: Style.theme.outlook
                relief: [0.4, 0.6, 0.45, 0.55, 0.35, 0.6, 0.5]
                onShownChanged: {
                    if (shown?.vista === undefined)
                        return;
                    shown.vista = true;
                    shown.swing = 12;
                    shown.concealed = Qt.binding(() => root.concealed);
                    shown.horizon = Qt.binding(() => shore.horizon);
                }
            }
        }
    }
}
