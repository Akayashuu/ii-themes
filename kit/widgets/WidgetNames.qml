pragma Singleton

import QtQuick
import Quickshell
import qs.modules.kit.core

Singleton {
    readonly property var known: ({
        crosshair: Lang.tr("Crosshair"),
        floatingImage: Lang.tr("Floating image"),
        fpsLimiter: Lang.tr("Frame limiter"),
        notes: Lang.tr("Notes"),
        recorder: Lang.tr("Recorder"),
        resources: Lang.tr("Resources"),
        volumeMixer: Lang.tr("Volume mixer")
    })
}
