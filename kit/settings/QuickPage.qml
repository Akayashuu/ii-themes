import QtQuick
import Quickshell
import Quickshell.Io
import qs.modules.common
import qs.modules.common.functions
import qs.modules.kit.controls
import qs.modules.kit.core
import qs.modules.kit.outfit
import qs.modules.kit.sidebar

Sheet {
    id: root
    readonly property var options: Config.options
    readonly property bool scenic: Settings.values.wallpaper !== "ii"
    readonly property string picture: FileUtils.trimFileProtocol(options.background.wallpaperPath)
    property bool dark: true

    function repaint(flags) {
        Quickshell.execDetached([Directories.wallpaperSwitchScriptPath, ...flags]);
    }

    function draw(script) {
        lottery.command = ["bash", FileUtils.trimFileProtocol(`${Directories.scriptPath}/colors/random/${script}`)];
        lottery.running = true;
    }

    Process {
        id: lottery
    }

    FileView {
        path: Directories.generatedMaterialThemePath
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            const painted = JSON.parse(text() || "{}").background;
            if (painted)
                root.dark = Style.skin.brightness(Qt.color(painted)) < 0.5;
        }
    }

    Panel {
        title: Lang.tr("Wallpaper")

        Item {
            id: easel
            readonly property bool stacked: width < 600
            width: parent.width
            implicitHeight: stacked ? controls.y + controls.height : Math.max(preview.height, controls.height)

            Rectangle {
                id: preview
                width: easel.stacked ? parent.width : Math.min(380, parent.width * 0.45)
                height: Math.round(width * 9 / 16)
                color: Outfit.shade(0.14)
                clip: true

                Image {
                    anchors.fill: parent
                    visible: root.scenic
                    mipmap: true
                    fillMode: Image.PreserveAspectCrop
                    source: root.scenic ? Themes.previewOf(Style.name) : ""
                }
                Image {
                    id: photo
                    anchors.fill: parent
                    visible: !root.scenic && status === Image.Ready
                    asynchronous: true
                    cache: false
                    mipmap: true
                    fillMode: Image.PreserveAspectCrop
                    sourceSize.width: 760
                    source: root.scenic || root.picture === "" ? "" : `file://${root.picture}`
                }
                Column {
                    anchors.centerIn: parent
                    width: parent.width - 24
                    visible: !root.scenic && photo.status !== Image.Ready && photo.status !== Image.Loading
                    spacing: 6

                    KitIcon {
                        anchors.horizontalCenter: parent.horizontalCenter
                        name: "warning"
                        iconSize: 26
                        color: Style.skin.alarm
                    }
                    KitLabel {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        wrapMode: Text.Wrap
                        color: Style.skin.ink
                        text: root.picture === "" ? Lang.tr("No picture chosen") : Lang.tr("Picture not found")
                    }
                    KitLabel {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        elide: Text.ElideMiddle
                        font.pixelSize: Style.noteSize
                        color: Style.noteInk
                        text: root.picture
                    }
                }
            }

            Column {
                id: controls
                x: easel.stacked ? 0 : preview.width + 20
                y: easel.stacked ? preview.height + 14 : 0
                width: parent.width - x
                spacing: 14

                Picker {
                    width: parent.width
                    value: root.scenic ? "theme" : "ii"
                    options: [{ value: "theme", icon: "palette", text: Lang.tr("Theme scenery") }, { value: "ii", icon: "wallpaper", text: Lang.tr("My picture") }]
                    onPicked: wallpaper => {
                        if (wallpaper === "ii" || !root.scenic)
                            Settings.save({ wallpaper });
                    }
                }
                KitLabel {
                    width: parent.width
                    wrapMode: Text.Wrap
                    font.pixelSize: Style.noteSize
                    color: Style.noteInk
                    text: root.scenic ? Lang.tr("The scenery follows the theme. Choosing a picture replaces it.") : Lang.tr("The chosen picture also sets the colours of the applications.")
                }
                Flow {
                    width: parent.width
                    spacing: 8

                    KitButton {
                        icon: "image_search"
                        text: Lang.tr("Choose a file")
                        hint: "Ctrl + Super + T"
                        onClicked: {
                            Settings.save({ wallpaper: "ii" });
                            root.repaint([]);
                        }
                    }
                    KitButton {
                        visible: root.options.policies.weeb === 1
                        enabled: !lottery.running
                        icon: "shuffle"
                        text: lottery.running ? Lang.tr("One moment...") : "Konachan"
                        hint: Lang.tr("Random picture, saved in Pictures/Wallpapers")
                        onClicked: {
                            Settings.save({ wallpaper: "ii" });
                            root.draw("random_konachan_wall.sh");
                        }
                    }
                    KitButton {
                        visible: root.options.policies.weeb === 1
                        enabled: !lottery.running
                        icon: "shuffle"
                        text: lottery.running ? Lang.tr("One moment...") : "osu!"
                        hint: Lang.tr("Seasonal osu! background, saved in Pictures/Wallpapers")
                        onClicked: {
                            Settings.save({ wallpaper: "ii" });
                            root.draw("random_osu_wall.sh");
                        }
                    }
                }
            }
        }
    }

    Panel {
        title: Lang.tr("Application colours")
        note: Lang.tr("For the windows and panels that do not follow the theme.")

        PickRow {
            name: Lang.tr("Mode")
            value: root.dark
            options: [{ value: false, icon: "light_mode", text: Lang.tr("Light") }, { value: true, icon: "dark_mode", text: Lang.tr("Dark") }]
            onPicked: dark => root.repaint(["--mode", dark ? "dark" : "light", "--noswitch"])
        }
        PickRow {
            name: Lang.tr("Palette")
            value: root.options.appearance.palette.type
            options: [
                { value: "auto", text: Lang.tr("Auto") },
                { value: "scheme-content", text: Lang.tr("True to the picture") },
                { value: "scheme-expressive", text: Lang.tr("Expressive") },
                { value: "scheme-fidelity", text: Lang.tr("Fidelity") },
                { value: "scheme-fruit-salad", text: Lang.tr("Fruit salad") },
                { value: "scheme-monochrome", text: Lang.tr("Monochrome") },
                { value: "scheme-neutral", text: Lang.tr("Neutral") },
                { value: "scheme-rainbow", text: Lang.tr("Rainbow") },
                { value: "scheme-tonal-spot", text: Lang.tr("Soft tones") }
            ]
            onPicked: palette => {
                root.options.appearance.palette.type = palette;
                root.repaint(["--noswitch"]);
            }
        }
        SideToggle {
            icon: "contrast"
            name: Lang.tr("Transparency")
            note: lit ? Lang.tr("The ii panels let the wallpaper show through") : Lang.tr("Opaque panels")
            lit: root.options.appearance.transparency.enable
            onToggled: on => root.options.appearance.transparency.enable = on
        }
    }

    Panel {
        title: Lang.tr("Bar and screen")

        PickRow {
            name: Lang.tr("Position")
            value: (root.options.bar.bottom ? 1 : 0) | (root.options.bar.vertical ? 2 : 0)
            options: [
                { value: 2, icon: "chevron_left", text: Lang.tr("Left side") },
                { value: 0, icon: "keyboard_arrow_up", text: Lang.tr("Top") },
                { value: 1, icon: "keyboard_arrow_down", text: Lang.tr("Bottom") },
                { value: 3, icon: "chevron_right", text: Lang.tr("Right side") }
            ]
            onPicked: side => {
                root.options.bar.bottom = (side & 1) !== 0;
                root.options.bar.vertical = (side & 2) !== 0;
            }
        }
        PickRow {
            name: Lang.tr("Style")
            value: root.options.bar.cornerStyle
            options: [{ value: 0, text: Lang.tr("Attached") }, { value: 1, text: Lang.tr("Floating") }, { value: 2, text: Lang.tr("Rectangle") }]
            onPicked: style => root.options.bar.cornerStyle = style
        }
        PickRow {
            name: Lang.tr("Rounded corners")
            value: root.options.appearance.fakeScreenRounding
            options: [{ value: 0, text: Lang.tr("Never") }, { value: 1, text: Lang.tr("Always") }, { value: 2, text: Lang.tr("Except in fullscreen") }]
            onPicked: corners => root.options.appearance.fakeScreenRounding = corners
        }
    }
}
