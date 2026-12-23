//@ pragma UseQApplication
//@ pragma Env QS_NO_RELOAD_POPUP=1
//@ pragma Env QT_QUICK_CONTROLS_STYLE=Basic

import QtQuick
import Quickshell
import qs.modules.kit.core
import qs.modules.kit.sidebar

ShellRoot {
    FloatingWindow {
        id: stage
        implicitWidth: 600
        implicitHeight: 700

        Board {
            id: board
            width: 600
        }
    }

    Player {
        window: stage

        steps: [
            () => {
                expect("no extension is offered", !Modules.names.includes("crypto") && !Modules.names.includes("promethee"));
                expect("the bar has no extension", Plugs.into("bar").length === 0);
                expect("the right panel keeps its own tabs", board.tabs.length === 3);
                Settings.save({ theme: "promethee" });
            },
            () => {
                expect("every theme stays available", Style.name === "promethee");
                Qt.quit();
            }
        ]
    }
}
