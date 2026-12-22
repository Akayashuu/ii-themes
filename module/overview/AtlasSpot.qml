import QtQuick

Item {
    id: root
    required property var realm
    required property int place
    readonly property var atlas: realm.atlas
    readonly property var berth: realm.spot(place)
    readonly property bool current: place === atlas.current
    readonly property bool settled: atlas.settled.includes(place)
    readonly property bool coveted: atlas.target === place && atlas.source !== place && atlas.source !== -1
    readonly property bool hovered: realm.hovering === place
    readonly property bool lit: current || coveted || hovered

    x: berth.x
    y: berth.y
    z: berth.depth * 100
    width: berth.width
    height: berth.height
}
