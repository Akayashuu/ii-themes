pragma Singleton

import QtQuick
import Quickshell
import qs.modules.common

Singleton {
    id: root
    readonly property string name: Lottery.active ? Lottery.drawn : Settings.values.theme
    property Theme theme: standard

    readonly property Component scene: theme.scene
    readonly property bool pixelated: theme.pixelated
    readonly property bool panoramic: theme.panoramic
    readonly property Skin skin: theme.skin
    readonly property bool vertical: Config.options.bar.vertical
    readonly property int edge: (vertical ? 0 : 2) + (Config.options.bar.bottom ? 1 : 0)
    readonly property bool dressed: Settings.values.barLook !== "ii"
    readonly property var forms: ["strip", "islands", "horizon", "capsule"]
    readonly property string barForm: forms.includes(Settings.values.barLook) ? Settings.values.barLook : theme.bar.form
    readonly property string panelForm: forms.includes(Settings.values.panelLook) ? Settings.values.panelLook : theme.panels.form
    readonly property bool reshaped: panelForm !== theme.panels.form
    readonly property color barGround: Qt.tint(card, skin.plate)
    readonly property color barInk: dressed ? skin.ink : Appearance.colors.colOnLayer1
    readonly property color barGlow: dressed ? skin.glow : Appearance.m3colors.m3primary
    readonly property color barDim: dressed ? skin.dim : Appearance.colors.colOnSurfaceVariant
    readonly property color barSoft: dressed ? Qt.tint(barGround, Qt.alpha(skin.ink, 0.74)) : Appearance.colors.colOnSurfaceVariant
    property bool roomy: false
    readonly property int bodySize: roomy ? 16 : 13
    readonly property int actionSize: roomy ? 15 : 12
    readonly property int noteSize: roomy ? 14 : 11
    readonly property int controlHeight: roomy ? 38 : 30
    readonly property color footing: roomy ? Qt.tint(barGround, Qt.alpha(skin.ink, 0.07)) : barGround
    readonly property color noteInk: roomy ? Qt.tint(barGround, Qt.alpha(skin.ink, 0.78)) : skin.dim
    readonly property bool animated: Settings.values.animations !== false
    readonly property real radius: pixelated ? 0 : Appearance.rounding.small
    readonly property color card: theme.card
    readonly property color inset: theme.inset
    readonly property color band: theme.band
    readonly property color track: theme.track
    readonly property color line: theme.line
    readonly property color text: theme.text
    readonly property color muted: theme.muted
    readonly property color neutral: theme.neutral
    readonly property color faint: theme.faint
    readonly property color alert: theme.alert
    readonly property color positive: theme.positive
    readonly property color accent: Settings.values.accent || theme.accent
    readonly property string family: {
        if (roomy)
            return Config.options.appearance.fonts.main;
        if (theme.family)
            return theme.family;
        if (pixelated)
            return Appearance.font.family.monospace;
        return dmSans.status === FontLoader.Ready ? dmSans.name : Appearance.font.family.main;
    }

    onNameChanged: wear()
    Component.onCompleted: wear()

    function wear() {
        theme = Themes.load(name) ?? standard;
    }

    function component(slot) {
        return theme.component(slot) ?? Dresses.component(Themes.lineageOf(theme), slot);
    }

    function trendColor(trend) {
        return trend === "up" ? positive : trend === "down" ? alert : muted;
    }

    Binding {
        when: root.dressed
        target: Appearance.sizes
        property: "baseVerticalBarWidth"
        value: Math.max(56, Math.min(96, Settings.values.barWidth))
    }

    Theme {
        id: standard
    }

    FontLoader {
        id: dmSans
        source: "../../../assets/fonts/DMSans.ttf"
    }
}
