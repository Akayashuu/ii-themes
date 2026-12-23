//@ pragma UseQApplication
//@ pragma Env QS_NO_RELOAD_POPUP=1
//@ pragma Env QT_QUICK_CONTROLS_STYLE=Basic

import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.services

ShellRoot {
    id: root
    property int population: 0
    property int frozen: 0

    PanelWindow {
        id: stage
        implicitWidth: 400
        implicitHeight: 300
        focusable: true
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

        Item {
            Item {
                TextInput {
                    id: field
                    width: 200
                }
            }
        }
        Item {
            Repeater {
                model: root.population
                delegate: Rectangle {
                    width: 4
                    height: 4
                }
            }
        }
    }

    Player {
        window: stage

        steps: [
            () => GlobalFocusGrab.addDismissable(stage),
            () => {
                expect("an open panel holds no focus by itself", !GlobalFocusGrab.typing);
                field.forceActiveFocus();
            },
            () => {
                expect("a field deep in the panel holds the focus", GlobalFocusGrab.typing);
                field.focus = false;
            },
            () => {
                expect("the field lets the focus go", !GlobalFocusGrab.typing);
                const begun = Date.now();
                root.population = 2000;
                root.frozen = Date.now() - begun;
            },
            () => {
                expect("a crowded panel opens without freezing the shell", root.frozen < 2000);
                GlobalFocusGrab.dismiss();
            },
            () => {
                expect("a dismissed panel is forgotten", GlobalFocusGrab.dismissable.length === 0 && !GlobalFocusGrab.typing);
                Qt.quit();
            }
        ]
    }
}
