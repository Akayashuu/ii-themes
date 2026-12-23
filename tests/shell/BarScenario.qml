//@ pragma UseQApplication
//@ pragma Env QS_NO_RELOAD_POPUP=1
//@ pragma Env QT_QUICK_CONTROLS_STYLE=Basic

import QtQuick
import Quickshell
import qs.modules.common
import qs.modules.kit.bar
import qs.modules.kit.core

ShellRoot {
    FloatingWindow {
        id: stage
        implicitWidth: 900
        implicitHeight: 300

        BarModules {
            id: modules
            width: vertical ? 64 : implicitWidth
        }
    }

    Player {
        window: stage

        function drawn() {
            return descendants(modules).filter(item => item.outlet === "bar" && item.filled && item.width > 0 && item.height > 0).map(item => item.module);
        }

        function wear(theme, vertical) {
            Config.options.bar.vertical = vertical;
            Settings.save({ theme: theme });
        }

        function expectEveryExtension(place) {
            expect(`every extension is drawn in ${place}`, JSON.stringify(drawn()) === '["crypto","promethee"]');
        }

        steps: [
            () => wear("grok", true),
            () => {},
            () => {
                expectEveryExtension("the vertical bar of an animated theme");
                wear("grok", false);
            },
            () => {},
            () => {
                expectEveryExtension("the horizontal bar of an animated theme");
                wear("shell", true);
            },
            () => {},
            () => {
                expectEveryExtension("the vertical bar of the shell theme");
                wear("shell", false);
            },
            () => {},
            () => {
                expectEveryExtension("the horizontal bar of the shell theme");
                Qt.quit();
            }
        ]
    }
}
