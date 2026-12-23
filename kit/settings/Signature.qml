import QtQuick
import qs.modules.kit.core
import qs.modules.kit.outfit

Item {
    id: root
    required property string name
    readonly property int grain: 6
    readonly property int swell: Style.pixelated ? grain : 4
    property int beat: 0

    implicitWidth: letters.implicitWidth
    implicitHeight: letters.implicitHeight + swell * 2

    Timer {
        running: root.visible && Style.animated
        repeat: true
        interval: 110
        onTriggered: root.beat++
    }

    Row {
        id: letters
        y: root.swell
        spacing: Style.pixelated ? 0 : 1

        Repeater {
            model: root.name.split("")
            delegate: Item {
                id: letter
                required property string modelData
                required property int index
                readonly property real crest: Style.animated ? Math.max(0, Math.sin(root.beat * 0.32 - index * 0.62)) : 0
                readonly property color ink: Qt.tint(Style.skin.ink, Qt.alpha(Style.skin.glow, Style.animated ? crest : 1))

                width: face.implicitWidth
                implicitHeight: face.implicitHeight

                Loader {
                    id: face
                    y: Style.pixelated ? -Math.round(letter.crest) * root.swell : -letter.crest * root.swell
                    sourceComponent: Style.pixelated ? pixels : curves
                }
                Component {
                    id: pixels
                    PixelText {
                        pixelSize: root.grain
                        text: letter.modelData
                        color: letter.ink
                        shade: Outfit.shade(0.26)
                    }
                }
                Component {
                    id: curves
                    KitLabel {
                        font.pixelSize: 48
                        font.weight: Font.Bold
                        text: letter.modelData
                        color: letter.ink
                    }
                }
            }
        }
    }
}
