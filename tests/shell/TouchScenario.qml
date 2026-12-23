//@ pragma UseQApplication
//@ pragma Env QS_NO_RELOAD_POPUP=1
//@ pragma Env QT_QUICK_CONTROLS_STYLE=Basic

import QtQuick
import Quickshell
import Quickshell.Io
import qs.services
import qs.modules.kit.controls
import qs.modules.kit.core
import qs.modules.kit.keyboard
import qs.modules.kit.music
import qs.modules.kit.notices

ShellRoot {
    id: root
    property int strikes: 0

    Process {
        running: true
        command: ["python3", "-B", Quickshell.env("FAKE_PLAYER")]
    }

    FloatingWindow {
        id: stage
        implicitWidth: 1200
        implicitHeight: 900
        color: "black"

        KeyPad {
            onStruck: root.strikes++
        }
        MusicPlayer {
            id: deck
            x: 740
            track: Track {
                player: Music.player
                watched: true
            }
        }
        NoticeStack {
            id: stack
            y: 420
            width: 420
            height: 460
        }
        KitButton {
            id: titled
            x: 740
            y: 600
            text: "hint"
            hint: "<b>title</b>"
        }
    }

    Player {
        id: player
        window: stage

        function key(label) {
            return find(item => item.keyData?.label === label);
        }

        function button(icon) {
            return descendants(deck).find(item => item.clicked && item.icon === icon);
        }

        function labelled(text) {
            return descendants(stack).find(item => item.clicked && item.text === text);
        }

        function notify(summary, body) {
            const call = ["Notify", "Mail", "0", "", summary, body, '["yes","Answer"]', "{}", "60000"];
            Quickshell.execDetached(["gdbus", "call", "--session", "--dest", "org.freedesktop.Notifications", "--object-path", "/org/freedesktop/Notifications", "--method", `org.freedesktop.Notifications.${call[0]}`, ...call.slice(1)]);
        }

        steps: [
            () => {},
            () => touch(key("a")),
            () => {
                expect("a key of the keyboard is struck", strikes === 1);
                touch(key("Shift"));
            },
            () => {
                expect("shift holds for the next key", Ydotool.shiftMode === 1);
                touch(key("s"));
            },
            () => {
                expect("shift lets go after a letter", Ydotool.shiftMode === 0 && strikes === 3);
                expect("a title is shown as it is written", deck.track.title.indexOf("Night") !== -1 && deck.track.playing);
                touch(button("pause"));
            },
            () => {
                expect("pausing reaches the player", !deck.track.playing && button("play_arrow") !== undefined);
                touch(button("play_arrow"));
            },
            () => {
                expect("playing again reaches the player", deck.track.playing);
                touch(button("skip_next"));
                touch(button("skip_previous"));
                touch(button("shuffle"));
                touch(button("open_in_new"));
                touch(descendants(deck).find(item => item.moved && item.ratio !== undefined), 0.5);
                notify("Meeting <b>now</b>", 'Hello <a href="https://a.example">you</a> <img src="http://127.0.0.1:9/p.png">');
            },
            () => {},
            () => {
                expect("a notification is shown", Notices.waiting.length === 1);
                expect("a summary is never read as markup", descendants(stack).some(item => item.text === "Meeting <b>now</b>" && item.textFormat === Text.PlainText));
                expect("no remote picture is asked for", !descendants(stack).some(item => String(item.text ?? "").includes("127.0.0.1")));
                touch(descendants(stack).find(item => item.countdown), 0.6);
            },
            () => {},
            () => {
                expect("a touched notification unfolds", labelled(Lang.tr("Copy")) !== undefined);
                touch(labelled(Lang.tr("Close")));
            },
            () => {},
            () => {
                expect("a closed notification leaves", Notices.waiting.length === 0);
                hover(titled);
            },
            () => {},
            () => {
                const hint = Array.from(titled.data).find(child => child.text === titled.hint);
                expect("hovering a button shows its hint", hint?.visible === true);
                expect("a hint is never read as markup", descendants(hint.contentItem).some(item => item.text === titled.hint && item.textFormat === Text.PlainText));
                Qt.quit();
            }
        ]
    }
}
