import QtQuick
import Quickshell
import qs.modules.kit.core

Item {
    id: root
    property var atlas
    property Component casing: null
    property Component cover: null
    property var berth: place => ({ x: 0, y: 0, width: 100, height: 60, depth: 1 })
    property var origin: (place, home) => ({ x: home.x, y: home.y + 60 * unit, width: home.width, height: home.height, depth: home.depth })
    property int unfolding: 260
    property real veil: 0.62
    property int hovering: -1
    property real reveal: Style.animated ? 0 : 1
    readonly property real unit: Math.min(width / 2496, height / 1440)
    readonly property real aspect: atlas.cell.width / atlas.cell.height
    property bool standing: true
    readonly property var places: !standing ? [] : Array.from({ length: atlas.capacity }, (unused, index) => atlas.firstPlace + index)
    readonly property bool searching: atlas.searching
    readonly property alias stage: stage
    property color ground: Style.barGround
    readonly property color flare: Math.abs(Style.skin.brightness(Style.skin.glow) - Style.skin.brightness(ground)) > 0.24 ? Style.skin.glow : Style.accent

    signal wheeled(int steps)

    Component.onCompleted: reveal = 1
    Component.onDestruction: standing = false

    Behavior on reveal {
        NumberAnimation {
            duration: root.unfolding
            easing.type: Easing.OutCubic
        }
    }

    function hover(place, inside) {
        if (inside)
            hovering = place;
        else if (hovering === place)
            hovering = -1;
    }

    function toss(seed) {
        const wave = Math.sin(seed * 127.1 + 311.7) * 43758.5453;
        return wave - Math.floor(wave);
    }

    function framed(centreX, centreY, breadth, depth = 1) {
        const tall = breadth / aspect;
        return { x: centreX - breadth / 2, y: centreY - tall / 2, width: breadth, height: tall, depth };
    }

    function spot(place) {
        const home = berth(place);
        if (reveal >= 1)
            return home;
        const from = origin(place, home);
        const along = (start, end) => start + (end - start) * reveal;
        return { x: along(from.x, home.x), y: along(from.y, home.y), width: along(from.width, home.width), height: along(from.height, home.height), depth: home.depth };
    }

    Rectangle {
        anchors.fill: parent
        z: 50
        color: Style.barGround
        opacity: root.searching ? root.veil : 0

        Behavior on opacity {
            NumberAnimation {
                duration: 160
            }
        }
    }

    Item {
        id: stage
        anchors.fill: parent
        z: 60
        opacity: root.searching ? 0 : 1
        visible: opacity > 0

        Behavior on opacity {
            NumberAnimation {
                duration: 140
            }
        }

        Repeater {
            model: root.places
            delegate: AtlasPlace {
                required property int modelData
                realm: root
                place: modelData
            }
        }

        Repeater {
            model: ScriptModel {
                values: root.standing ? root.atlas.dwellers : []
            }
            delegate: AtlasWindow {
                required property var modelData
                toplevel: modelData
                facts: root.atlas.windowOf(modelData)
                realm: root
            }
        }

        Repeater {
            model: root.cover ? root.places : []
            delegate: AtlasSpot {
                id: lid
                required property int modelData
                realm: root
                place: modelData
                z: berth.depth * 100 + 20

                Mount {
                    piece: root.cover
                    spot: lid
                }
            }
        }
    }
}
