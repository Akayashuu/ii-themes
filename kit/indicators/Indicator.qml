import QtQuick
import qs.modules.kit.core

Item {
    id: root
    required property real value
    required property string icon
    required property string name
    property real from: 0
    property real to: 1
    readonly property real ratio: Math.max(0, Math.min(1, (value - from) / Math.max(0.001, to - from)))
    readonly property bool silent: value <= 0 || icon.endsWith("_off")
    readonly property var skin: Style.skin
    property real shown: ratio
    readonly property var vitals: ({
        awake: !silent,
        asleep: silent,
        level: silent ? 0 : shown,
        agitation: silent ? 0 : shown,
        stormy: value > 1
    })

    readonly property color tone: vitals.stormy ? Style.skin.alarm : silent ? skin.dim : skin.glow
    readonly property string figure: `${Math.round(value * 100)}`

    implicitWidth: panel.implicitWidth
    implicitHeight: panel.implicitHeight

    Behavior on shown {
        enabled: Style.animated
        NumberAnimation {
            duration: 180
            easing.type: Easing.OutCubic
        }
    }

    Loader {
        id: panel
        sourceComponent: ({ islands: pill, capsule: score, strip: ribbon })[Style.panelForm] ?? vista
    }

    Component {
        id: vista
        IndicatorVista {
            source: root
        }
    }
    Component {
        id: pill
        IndicatorPill {
            source: root
        }
    }
    Component {
        id: score
        IndicatorScore {
            source: root
        }
    }
    Component {
        id: ribbon
        IndicatorRibbon {
            source: root
        }
    }
}
