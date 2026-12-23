//@ pragma UseQApplication
//@ pragma Env QS_NO_RELOAD_POPUP=1
//@ pragma Env QT_QUICK_CONTROLS_STYLE=Basic

import QtQuick
import Quickshell
import qs.modules.kit.clock
import qs.modules.kit.core
import qs.modules.kit.probe
import qs.modules.kit.sidebar

ShellRoot {
    id: root
    property string query: "one"

    Services {}

    FloatingWindow {
        id: stage
        implicitWidth: 600
        implicitHeight: 700

        Column {
            width: 600

            Outlet {
                id: overview
                width: parent.width
                name: "overview"
                given: ({ query: root.query })
            }
            Outlet {
                id: lock
                width: parent.width
                name: "lock"
            }
            ClockPlugs {
                id: clock
                width: parent.width
            }
            Board {
                id: board
                width: parent.width
            }
            Slot {
                id: badge
                name: "probe.badge"
                given: ({ lit: true })
                fallback: Component {
                    Item {
                        required property bool lit
                        readonly property string wears: "nothing"
                    }
                }
            }
        }
    }

    Player {
        window: stage

        function answer() {
            return descendants(overview).find(item => item.answer);
        }

        function tabOf(name) {
            return board.tabs.findIndex(tab => tab.name === name);
        }

        steps: [
            () => Settings.save({ theme: "grok" }),
            () => {
                expect("an extension is offered wherever it declares a plug", ["bar", "clock", "desktop", "sidebar.right", "overview"].every(outlet => Plugs.shows("probe", outlet)));
                expect("an added extension comes last in the bar", JSON.stringify(Plugs.into("bar")) === '["promethee","probe"]');
                expect("a plug receives what its place gives", answer()?.text === "= one");
                root.query = "two";
            },
            () => {
                expect("a plug follows what its place gives", answer()?.text === "= two");
                expect("a plug that lacks a property is left out alone", lock.implicitHeight === 0);
                expect("a plug of the date window is framed", clock.implicitHeight > 0);
                expect("a plug of the right panel is a tab", tabOf("Probe") === board.tabs.length - 1);
                board.memory.tab = tabOf("Probe");
            },
            () => {
                expect("the tab of an extension opens", board.tab === tabOf("Probe") && descendants(board).some(item => item.text === "Probe" && item.module === undefined && item.clicked === undefined));
                expect("a service starts with the shell and its feed restarts", Probe.beats > 1);
                expect("a feed reports a line that is not JSON", Probe.garbled > 0);
                expect("a dress replaces a slot of the extension", badge.shown?.wears === "grok" && badge.shown?.lit === true);
                Settings.save({ theme: "singularity" });
            },
            () => {
                expect("a theme wears the dress of its parent", badge.shown?.wears === "grok");
                Settings.save({ theme: "japan" });
            },
            () => {
                expect("a theme without a dress keeps the usual drawing", badge.shown?.wears === "nothing");
                Plugs.show("probe", "clock", false);
                Plugs.show("probe", "bar", false);
            },
            () => {
                expect("a place can be left alone", clock.implicitHeight === 0 && !Plugs.shows("probe", "clock") && Plugs.shows("probe", "overview"));
                expect("leaving the bar keeps the others in it", JSON.stringify(Settings.values.bar) === '["promethee"]');
                Plugs.show("probe", "clock", true);
                Plugs.show("probe", "bar", true);
            },
            () => {
                expect("a place can be taken back", clock.implicitHeight > 0);
                expect("coming back to the bar goes last", JSON.stringify(Settings.values.bar) === '["promethee","probe"]');
                Qt.quit();
            }
        ]
    }
}
