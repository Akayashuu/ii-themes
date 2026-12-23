//@ pragma UseQApplication
//@ pragma Env QS_NO_RELOAD_POPUP=1
//@ pragma Env QT_QUICK_CONTROLS_STYLE=Basic

import QtQuick
import Quickshell
import qs.modules.kit.core
import qs.modules.kit.keyboard
import qs.modules.kit.lock
import qs.modules.kit.music
import qs.modules.kit.viewfinder
import qs.modules.kit.widgets

ShellRoot {
    FloatingWindow {
        id: window
        implicitWidth: 1920
        implicitHeight: 1080

        LockStage {
            id: lock
            readonly property var screens: [[1920, 1080], [1280, 720], [1080, 1920], [800, 600]]
            property int screen: 0
            width: screens[screen][0]
            height: screens[screen][1]
            context: QtObject {
                property string currentText: ""
                property bool unlockInProgress: false
                property bool fingerprintsConfigured: false
                property var targetAction: null
                property int attempts: 0
                signal shouldReFocus()

                function resetClearTimer() {}
                function resetTargetAction() {}
                function tryUnlock() {
                    attempts++;
                }
            }
        }
        KeyboardStage {
            id: keyboard
            shore: 1920
        }
        MusicLayout {
            id: music
            track: Track {
                player: null
            }
        }
        WidgetTray {
            id: tray
        }
        CaptureFrame {
            id: capture
            width: 300
            height: 200
            size: Qt.size(width, height)
            taken: false
        }
    }

    Player {
        id: player
        readonly property var visits: [["tetris", "theme"], ["gemini", "theme"], ["shell", "theme"], ...Style.forms.map(form => ["grok", form])]
        property var shapes: ({ keyboard: {}, music: {} })
        window: window

        function boundsOf(item) {
            const corner = item.mapToItem(lock, 0, 0);
            return Qt.rect(corner.x, corner.y, item.width, item.height);
        }

        function expectDesk(place) {
            const [clock, desk, field] = [item => item.leaning !== undefined, item => item.verdict !== undefined && item.take, item => item.room !== undefined].map(trait => descendants(lock).find(trait));
            const [face, bounds, entry] = [clock, desk, field].map(boundsOf);
            expect(`the password field stays on the screen in ${place}`, entry.x >= 0 && entry.width > 180 && entry.x + entry.width <= lock.width && entry.y + entry.height <= lock.height);
            expect(`the desk stays on the screen in ${place}`, bounds.x >= 0 && bounds.y + bounds.height <= lock.height);
            expect(`the clock stays above the password in ${place}`, face.y >= 0 && face.y + face.height <= bounds.y);
        }

        function expectScene(theme, look) {
            const place = `${theme} with the look ${look}`;
            expectDesk(`${place} on ${lock.width}x${lock.height}`);
            expect(`the keyboard holds its keys in ${place}`, keyboard.implicitHeight > 250 && keyboard.implicitWidth >= 760);
            expect(`the capture frame is drawn in ${place}`, descendants(capture).length > 3);
            expect(`the tray of the widgets holds its buttons in ${place}`, tray.implicitWidth > 300);
            shapes.keyboard[Style.panelForm] = `${keyboard.implicitWidth}x${keyboard.implicitHeight}`;
            shapes.music[Style.panelForm] = music.implicitHeight;
        }

        function visit([theme, look]) {
            return [
                () => Settings.save({ theme, panelLook: look }),
                () => {
                    expectScene(theme, look);
                    lock.context.currentText = "";
                    type("a");
                },
                () => expect(`the keys reach the password in ${theme} with the look ${look}`, lock.context.currentText === "a"),
                ...[1, 2, 3].map(screen => () => {
                    lock.screen = screen;
                    expectDesk(`${theme} with the look ${look} on ${lock.width}x${lock.height}`);
                }),
                () => lock.screen = 0
            ];
        }

        steps: [
            ...[].concat(...visits.map(visit)),
            () => expect("each form draws its own keyboard", new Set(Object.values(shapes.keyboard)).size === Style.forms.length),
            () => expect("each form draws its own player", new Set(Object.values(shapes.music)).size === Style.forms.length),
            () => Qt.quit()
        ]
    }
}
