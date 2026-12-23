//@ pragma UseQApplication
//@ pragma Env QS_NO_RELOAD_POPUP=1
//@ pragma Env QT_QUICK_CONTROLS_STYLE=Basic

import QtQuick
import Quickshell
import qs.modules.kit.promethee

ShellRoot {
    FloatingWindow {
        id: stage
        implicitWidth: 200
        implicitHeight: 200
    }

    Player {
        window: stage

        steps: [
            () => Promethee.launch(),
            () => {
                expect("Promethee is launched from the shell", true);
                Qt.quit();
            }
        ]
    }
}
