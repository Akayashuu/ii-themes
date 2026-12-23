//@ pragma UseQApplication
//@ pragma Env QS_NO_RELOAD_POPUP=1
//@ pragma Env QT_QUICK_CONTROLS_STYLE=Basic

import QtQuick
import Quickshell
import qs.modules.common
import qs.modules.kit.core
import qs.modules.kit.settings

ShellRoot {
    SettingsWindow {
        id: settingsWindow
    }

    Player {
        id: player
        window: settingsWindow

        function card(name) {
            return find(item => item.name === name && item.drawing !== undefined);
        }

        function choose(name) {
            card(name).clicked(null);
        }

        function toggle(name) {
            card(name).toggled();
        }

        function flip(name) {
            find(item => item.toggled && item.name === name).clicked(null);
        }

        function flipPlace(module, name) {
            const panel = find(item => item.places && item.module === module);
            descendants(panel).find(item => item.toggled && item.name === name).clicked(null);
        }

        steps: [
            () => expect("the gallery opens on the current theme", card("japan") !== undefined && card("grok").lit),
            () => choose("japan"),
            () => readConfig(),
            () => {
                expect("choosing a theme writes it", config().theme === "japan");
                expect("choosing a theme keeps the other keys", config().machines?.length === 2 && config().mine?.a[1] === 2 && config().random?.mine === 1);
                expect("the window wears the chosen theme", Style.name === "japan" && card("japan").lit);
                press(Lang.tr("Next theme"));
            },
            () => {
                expect("the next theme follows", Style.name === Themes.names[Themes.names.indexOf("japan") + 1]);
                press(Lang.tr("Previous theme"));
            },
            () => {
                expect("the previous theme comes back", Style.name === "japan");
                press(Lang.tr("Games"));
            },
            () => {
                expect("a group filters the gallery", card("snake") !== undefined && card("japan") === undefined);
                press(Lang.tr("All (%1)", Themes.names.length));
            },
            () => press(Lang.tr("Random")),
            () => {
                press(Lang.tr("Every hour"));
                toggle("snake");
                toggle("pong");
            },
            () => readConfig(),
            () => {
                expect("the draw is written", config().theme === "random" && config().random?.every === "hour" && config().random?.mine === 1);
                expect("unchecked themes leave the draw", config().random?.themes.length === Themes.names.length - 2 && !config().random.themes.includes("snake"));
                toggle("snake");
                toggle("pong");
            },
            () => {
                expect("a complete draw is stored as an empty list", Settings.values.random.themes.length === 0);
                Settings.save({ random: { themes: ["grok"] } });
            },
            () => toggle("grok"),
            () => {
                expect("the last theme of a draw cannot be unchecked", Settings.values.random.themes.length === 1);
                replaceConfig('{"theme":"tetris","machines":[]}');
            },
            () => {
                expect("a config replaced outside is read", Settings.values.theme === "tetris" && Style.name === "tetris");
                choose("noel");
            },
            () => run("sed -i s/noel/tux/ $config"),
            () => {
                expect("an outside change after a write is read", Settings.values.theme === "tux");
                replaceConfig('{"theme": oops');
            },
            () => {
                expect("an invalid config is reported", Settings.invalid);
                choose("matrix");
                Settings.flush();
            },
            () => readConfig(),
            () => {
                expect("an invalid config is never overwritten", output === '{"theme": oops');
                replaceConfig('{"theme":"grok"}');
            },
            () => {
                expect("a repaired config is read again", !Settings.invalid && Settings.values.theme === "grok");
                press(Lang.tr("Look"));
            },
            () => {},
            () => {
                expect("a page opens from its button", settingsWindow.shown === 1);
                ["RAM", "Swap", "CPU", Lang.tr("Disks")].forEach(press);
            },
            () => {
                expect("one metric always remains", Settings.values.metrics.length === 1);
                press("RAM");
                press("CPU");
            },
            () => {
                expect("metrics keep the order they were chosen in", JSON.stringify(Settings.values.metrics.slice(0, 2)) === '["ram","cpu"]');
                press(Lang.tr("Orbit"));
                press(Lang.tr("Stacked"));
                press(Lang.tr("Still"));
            },
            () => {
                expect("the look choices are saved", Settings.values.overview === "orbit" && Settings.values.layout === "rows" && Settings.values.wallpaper === "still");
                settingsWindow.turn(1);
            },
            () => {},
            () => {
                expect("the next page opens", settingsWindow.shown === 2);
                expect("an extension shows wherever it plugs by default", Plugs.shows("promethee", "bar"));
                flipPlace("promethee", Lang.tr("Bar"));
            },
            () => {
                expect("an extension leaves the bar from its panel", !Plugs.shows("promethee", "bar") && !Settings.values.bar.includes("promethee"));
                flipPlace("promethee", Lang.tr("Bar"));
            },
            () => {
                expect("an extension comes back to the bar", Plugs.shows("promethee", "bar"));
                settingsWindow.turn(1);
            },
            () => {},
            () => {
                [Lang.tr("Bottom"), Lang.tr("Floating"), Lang.tr("Soft tones"), Lang.tr("Light"), Lang.tr("Never")].forEach(press);
            },
            () => {
                expect("the bar options reach the config of ii", Config.options.bar.bottom && !Config.options.bar.vertical && Config.options.bar.cornerStyle === 1);
                expect("the look options reach the config of ii", Config.options.appearance.palette.type === "scheme-tonal-spot" && Config.options.appearance.fakeScreenRounding === 0);
                press("Konachan");
            },
            () => {
                expect("choosing a picture hands the wallpaper back to ii", Settings.values.wallpaper === "ii");
                settingsWindow.turn(-4);
            },
            () => {},
            () => {
                expect("pages go round", settingsWindow.shown === settingsWindow.pages.length - 1);
                settingsWindow.current = 0;
            },
            () => {},
            () => {
                press(Lang.tr("Copy its path"));
                expect("copying the path is confirmed", settingsWindow.copied);
                choose("tetris");
                settingsWindow.close();
            }
        ]
    }
}
