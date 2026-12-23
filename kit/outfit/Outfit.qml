pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.modules.common
import qs.modules.kit.core
import qs.services

Singleton {
    id: root
    property bool worn: false
    property bool narrow: false
    readonly property bool dyed: worn && !Style.theme.followsShell
    readonly property var skin: Style.skin
    readonly property color base: Style.barGround
    readonly property bool square: worn && Style.pixelated
    readonly property var palette: ({
        darkmode: skin.brightness(base) < 0.5,
        m3background: shade(0),
        m3onBackground: shade(1),
        m3surface: shade(0),
        m3surfaceDim: shade(0),
        m3surfaceBright: shade(0.22),
        m3surfaceContainerLowest: shade(0),
        m3surfaceContainerLow: shade(0.12),
        m3surfaceContainer: shade(0.18),
        m3surfaceContainerHigh: shade(0.2),
        m3surfaceContainerHighest: shade(0.26),
        m3surfaceVariant: shade(0.2),
        m3surfaceTint: skin.glow,
        m3onSurface: shade(1),
        m3onSurfaceVariant: shade(0.86),
        m3inverseSurface: shade(1),
        m3inverseOnSurface: shade(0),
        m3outline: shade(0.74),
        m3outlineVariant: shade(0.28),
        m3primary: skin.glow,
        m3onPrimary: skin.facing(skin.glow),
        m3primaryContainer: glint(0.24),
        m3onPrimaryContainer: shade(1),
        m3inversePrimary: glint(0.5),
        m3secondary: glint(0.7),
        m3onSecondary: shade(0),
        m3secondaryContainer: shade(0.2),
        m3onSecondaryContainer: shade(1),
        m3tertiary: skin.rise,
        m3onTertiary: skin.facing(skin.rise),
        m3tertiaryContainer: Tones.blend(base, skin.rise, 0.24),
        m3onTertiaryContainer: shade(1),
        m3error: skin.alarm,
        m3onError: skin.facing(skin.alarm),
        m3errorContainer: Tones.blend(base, skin.alarm, 0.3),
        m3onErrorContainer: shade(1),
        m3success: skin.rise,
        m3onSuccess: skin.facing(skin.rise),
        m3successContainer: Tones.blend(base, skin.rise, 0.3),
        m3onSuccessContainer: shade(1)
    })
    readonly property var corners: ["unsharpen", "unsharpenmore", "verysmall", "small", "normal", "large", "verylarge", "full", "windowRounding"]

    onDyedChanged: dyed ? dress() : wallpaperColours.reload()
    onPaletteChanged: Qt.callLater(dress)

    function shade(strength) {
        return Tones.blend(base, skin.ink, strength);
    }

    function glint(strength) {
        return Tones.blend(base, skin.glow, strength);
    }

    function corner(outer, height) {
        return square ? 0 : outer ? height / 2 : Appearance.rounding.unsharpenmore;
    }

    function dress() {
        if (!dyed)
            return;
        for (const [name, tone] of Object.entries(palette))
            Appearance.m3colors[name] = tone;
    }

    function undress() {
        if (!dyed && wallpaperColours.text())
            MaterialThemeLoader.applyColors(wallpaperColours.text());
    }

    FileView {
        id: wallpaperColours
        path: Directories.materialThemePath ?? Directories.generatedMaterialThemePath
        printErrors: false
        onLoaded: root.undress()
    }

    Connections {
        target: Appearance.m3colors

        function onM3backgroundChanged() {
            Qt.callLater(root.dress);
        }

        function onM3primaryChanged() {
            Qt.callLater(root.dress);
        }
    }

    Instantiator {
        model: root.corners
        delegate: Binding {
            required property string modelData
            when: root.square
            target: Appearance.rounding
            property: modelData
            value: 0
        }
    }

    Instantiator {
        model: [["smaller", 14], ["smallie", 15], ["small", 16], ["normal", 17], ["large", 18], ["larger", 20], ["huge", 24], ["hugeass", 24]]
        delegate: Binding {
            required property var modelData
            when: root.worn && Style.roomy
            target: Appearance.font.pixelSize
            property: modelData[0]
            value: modelData[1]
        }
    }
}
