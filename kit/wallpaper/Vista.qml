import QtQuick
import qs.modules.kit.core

Item {
    id: root
    required property var vitals
    property var relief: Climate.relief
    property bool awake: true
    readonly property int unit: Math.max(1, Math.round(height / Style.theme.definition))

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
            given: ({ vitals: root.vitals, relief: root.relief })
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
