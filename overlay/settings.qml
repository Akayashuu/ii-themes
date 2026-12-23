//@ pragma UseQApplication
//@ pragma Env QS_NO_RELOAD_POPUP=1
//@ pragma Env QT_QUICK_CONTROLS_STYLE=Basic
//@ pragma Env QT_QUICK_FLICKABLE_WHEEL_DECELERATION=10000
//@ pragma Env QT_SCALE_FACTOR=1

import QtQuick
import Quickshell
import qs.modules.kit.core
import qs.modules.kit.settings

ShellRoot {
    id: root
    readonly property bool themed: Settings.values.settings !== "ii"
    property bool settled: false

    onThemedChanged: {
        if (!settled)
            return;
        Settings.flush();
        Quickshell.reload(true);
    }

    LazyLoader {
        active: Settings.ready
        component: root.themed ? kit : original
        onActiveChanged: root.settled = true
    }

    Component {
        id: kit
        SettingsWindow {}
    }
    Component {
        id: original
        Upstreamsettings {}
    }
}
