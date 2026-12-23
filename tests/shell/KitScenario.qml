//@ pragma UseQApplication
//@ pragma Env QS_NO_RELOAD_POPUP=1
//@ pragma Env QT_QUICK_CONTROLS_STYLE=Basic

import QtQuick
import Quickshell
import qs.modules.common
import qs.modules.kit.core
import qs.modules.kit.notices
import qs.modules.kit.outfit
import qs.modules.kit.overview

ShellRoot {
    id: root
    property int beats: 0
    property int beatsBefore: 0

    FloatingWindow {
        id: stage
        implicitWidth: 600
        implicitHeight: 400

        Column {
            Repeater {
                model: ["http://a;pkexec;", "http://b.example?$(pkexec)", "https://c.example$(pkexec)/", "http://d'$(pkexec)'/"]
                delegate: SeekerResult {
                    required property string modelData
                    width: 600
                    query: ""
                    entry: ({ name: modelData, type: "", rawValue: "", actions: [] })
                }
            }
        }
    }

    Beat {
        id: beat
        running: false
        interval: 100
        onTriggered: root.beats++
    }

    Player {
        window: stage

        function bodyOf(body) {
            return Notices.bodyOf({ body: body, appName: "Mail", summary: "" });
        }

        steps: [
            () => {
                Outfit.worn = true;
                Settings.save({ theme: "japan" });
            },
            () => {},
            () => {
                expect("the shell wears the colours of the theme", Qt.colorEqual(Appearance.m3colors.m3primary, Style.skin.glow));
                Settings.save({ theme: "shell" });
            },
            () => {},
            () => {
                expect("a theme that follows the shell gives the wallpaper colours back", Qt.colorEqual(Appearance.m3colors.m3primary, "#123456"));
                expect("a theme that follows the shell wears them", Qt.colorEqual(Style.accent, "#123456"));
            },
            () => {
                const plain = "see https://example.org/a?b=1 and http://localhost:3000";
                expect("ordinary links give their site", JSON.stringify(Foreign.sites(plain)) === '["https://example.org","http://localhost:3000"]');
                expect("a site is given once", Foreign.sites("https://a.example/1 https://a.example/2").length === 1);
                expect("a site never carries what follows it", JSON.stringify(Foreign.sites("http://b.example?$(id)")) === '["http://b.example"]');
                expect("a trapped address gives no site", ["http://a;id;", "http://$(id)", "http://a'b/", "http://a`id`", "http://a@b/"].every(text => Foreign.sites(text).length === 0));
                expect("a shortened address gives no site", Foreign.sites("https://exam…").length === 0);
            },
            () => {
                expect("a local picture is shown", Foreign.picture("/tmp/a.png") === "/tmp/a.png" && Foreign.picture("image://icon/a") !== "");
                expect("a remote picture is refused", ["http://a.example/p.png", "//a.example/p.png", "ftp://a/p"].every(source => Foreign.picture(source) === ""));
            },
            () => {
                expect("a notification keeps its emphasis", bodyOf("<b>now</b>\nthen") === "<b>now</b><br/>then");
                expect("a notification keeps its safe links", bodyOf('<a href="https://a.example/x">go</a>') === '<a href="https://a.example/x">go</a>');
                expect("a notification loses its script links", bodyOf('<a href="javascript:alert(1)">go</a>') === "<a>go</a>");
                expect("a notification loses its file links", bodyOf('<a href="file:///etc/passwd">go</a>') === "<a>go</a>");
                expect("a notification loses its remote pictures", bodyOf('<img src="http://a.example/p.png" alt="p">seen') === "seen");
                expect("an unfinished tag is shown as text", bodyOf('1 < 2 <img src="http://a.example/p.png"').indexOf("<img") === -1);
            },
            () => {
                expect("nothing beats without a listener", Pulse.listeners === 0);
                beatsBefore = Pulse.count;
            },
            () => {
                expect("the pulse sleeps without a listener", Pulse.count === beatsBefore);
                beat.running = true;
            },
            () => {},
            () => {
                expect("a beat follows its interval", beats >= 5 && beats <= 13);
                Settings.save({ animations: false });
            },
            () => beatsBefore = beats,
            () => {
                expect("a beat stops with the animations", !Style.animated && beats === beatsBefore && Pulse.listeners === 0);
                Settings.save({ animations: true });
            },
            () => {},
            () => {
                expect("a beat comes back with the animations", beats > beatsBefore && Pulse.listeners === 1);
                beat.destroy();
            },
            () => Qt.quit()
        ]
    }
}
