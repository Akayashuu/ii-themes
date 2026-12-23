import QtQuick

Dress {
    id: root
    property Component scene: null
    property bool pixelated: scene !== null
    property bool followsShell: false
    property Skin skin: Skin {}
    property TerminalPrompt prompt: TerminalPrompt {}
    property BarLayout bar: BarLayout {}
    property PanelLayout panels: PanelLayout {
        form: root.bar.form
    }
    property string outlook: "machines"
    property real skyline: 0.7
    property int definition: 480
    property int focalHeight: 165
    readonly property bool panoramic: component("kit.backdrop") !== null

    property color card: "#262626"
    property color accent: "#df633a"
    property color text: "#f2f2f2"

    property color inset: pixelated ? card : Tones.blend(card, text, 0.05)
    property color band: pixelated ? card : Tones.blend(card, "#000000", 0.16)
    property color line: pixelated ? Tones.blend(card, Tones.blend(accent, text, 0.5), 0.2) : Qt.alpha(text, 0.07)
    property color track: pixelated ? line : Tones.blend(card, text, 0.11)
    property color muted: Tones.blend(card, text, 0.58)
    property color neutral: Tones.blend(card, text, 0.72)
    property color faint: pixelated ? muted : Tones.blend(card, text, 0.34)
    property color alert: "#ff5f6d"
    property color positive: "#3ecf6e"
    property string family: ""
}
