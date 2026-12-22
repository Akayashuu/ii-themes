import QtQuick
import qs.modules.kit.core

Item {
    id: root
    required property bool deserted
    required property bool hidden
    readonly property string mode: Settings.values.wallpaper
    readonly property bool lively: !hidden && mode !== "still" && (mode !== "free" || deserted)
    readonly property bool awake: lively || settling.running
    readonly property int unit: Math.max(1, Math.round(height / Style.theme.definition))
    readonly property var scenery: [Style.theme, width, height, visible]

    onSceneryChanged: settling.restart()

    Timer {
        id: settling
        running: true
        interval: 2500
    }

    Rectangle {
        id: stage
        width: Math.ceil(root.width / root.unit)
        height: Math.ceil(root.height / root.unit)
        visible: root.awake
        color: Style.card
        clip: true

        Slot {
            anchors.fill: parent
            name: "kit.wallpaper"
            given: ({ vitals: Climate.vitals, relief: Climate.relief })
            fallback: Component {
                Backdrop {
                    module: Style.theme.outlook
                    onShownChanged: {
                        if (shown?.vista === undefined)
                            return;
                        shown.vista = true;
                        shown.horizon = Qt.binding(() => Math.round(height * Style.theme.skyline / 3) * 3);
                    }
                }
            }
        }
    }

    ShaderEffectSource {
        width: stage.width * root.unit
        height: stage.height * root.unit
        sourceItem: stage
        hideSource: true
        live: root.awake
        smooth: false
        textureSize: Qt.size(stage.width, stage.height)
    }
}
