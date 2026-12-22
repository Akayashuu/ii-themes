import QtQuick
import qs.modules.kit.core

Item {
    id: root
    property real girth: 38
    property real lift: 0.4
    property real ringed: 1
    property real twin: 0
    property real prism: 0
    property color night: Style.card
    property color haze: Style.accent
    property color sea: Style.accent
    property color land: Style.skin.glow
    property color light: Style.text
    property color band: Style.skin.glow

    Etching {
        property real girth: root.girth
        property real ringed: root.ringed
        property real twin: root.twin
        property real prism: root.prism
        property color night: root.night
        property color haze: root.haze
        property color sea: root.sea
        property color land: root.land
        property color light: root.light
        property color band: root.band
        readonly property vector2d centre: Qt.vector2d(Math.round(width / 2), Math.round(height * root.lift))
        readonly property real spin: beat * 0.02

        fragmentShader: Qt.resolvedUrl("../shaders/planet.frag.qsb")
    }
}
