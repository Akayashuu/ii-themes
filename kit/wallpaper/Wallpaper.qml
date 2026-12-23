import QtQuick
import qs.modules.kit.core

Vista {
    id: root
    required property bool deserted
    required property bool hidden
    readonly property string mode: Settings.values.wallpaper
    readonly property bool lively: !hidden && mode !== "still" && (mode !== "free" || deserted)
    readonly property var scenery: [Style.theme, width, height, visible]

    vitals: Climate.vitals
    awake: lively || settling.running
    onSceneryChanged: settling.restart()

    Timer {
        id: settling
        running: true
        interval: 2500
    }
}
