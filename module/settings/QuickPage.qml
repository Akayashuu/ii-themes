import QtQuick
import Quickshell
import Quickshell.Io
import qs.modules.common
import qs.modules.common.functions
import qs.modules.kit.core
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

    Plate {
        width: parent.width
        title: "Fond d'écran"

        Item {
            id: easel
            readonly property bool stacked: width < 620
            width: parent.width
            implicitHeight: stacked ? controls.y + controls.height : Math.max(preview.height, controls.height)

            Rectangle {
                id: preview
                width: easel.stacked ? parent.width : Math.min(380, parent.width * 0.45)
                height: Math.round(width * 9 / 16)
                color: Qt.tint(Style.barGround, Qt.alpha(Style.skin.ink, 0.1))
                clip: true

                Image {
                    anchors.fill: parent
                    visible: root.scenic
                    mipmap: true
                    fillMode: Image.PreserveAspectCrop
                    source: root.scenic && Style.name ? Qt.resolvedUrl(`thumbs/${Style.name}.png`) : ""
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
                        color: Style.alert
                    }
                    KitLabel {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        wrapMode: Text.Wrap
                        color: Style.skin.ink
                        text: root.picture === "" ? "Aucune image choisie" : "Image introuvable"
                    }
                    KitLabel {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        elide: Text.ElideMiddle
                        font.pixelSize: 11
                        color: Style.skin.dim
                        text: root.picture
                    }
                }
            }

            Column {
                id: controls
                x: easel.stacked ? 0 : preview.width + 14
                y: easel.stacked ? preview.height + 10 : 0
                width: parent.width - x
                spacing: 8

                Picker {
                    width: parent.width
                    value: root.scenic ? "theme" : "ii"
                    options: [{ value: "theme", icon: "palette", text: "Décor du thème" }, { value: "ii", icon: "wallpaper", text: "Mon image" }]
                    onPicked: wallpaper => {
                        if (wallpaper === "ii" || !root.scenic)
                            Settings.save({ wallpaper });
                    }
                }
                KitLabel {
                    width: parent.width
                    wrapMode: Text.Wrap
                    font.pixelSize: 12
                    color: Style.skin.dim
                    text: root.scenic ? "Le décor suit le thème. Choisir une image la remplacera." : "L'image choisie sert aussi à calculer les couleurs des applications."
                }
                Flow {
                    width: parent.width
                    spacing: 6

                    SideButton {
                        icon: "image_search"
                        text: "Choisir un fichier"
                        hint: "Ctrl + Super + T"
                        onClicked: {
                            Settings.save({ wallpaper: "ii" });
                            root.repaint([]);
                        }
                    }
                    SideButton {
                        visible: root.options.policies.weeb === 1
                        enabled: !lottery.running
                        icon: "shuffle"
                        text: lottery.running ? "Patiente..." : "Konachan"
                        hint: "Image au hasard, enregistrée dans Images/Wallpapers"
                        onClicked: {
                            Settings.save({ wallpaper: "ii" });
                            root.draw("random_konachan_wall.sh");
                        }
                    }
                    SideButton {
                        visible: root.options.policies.weeb === 1
                        enabled: !lottery.running
                        icon: "shuffle"
                        text: lottery.running ? "Patiente..." : "osu!"
                        hint: "Fond de saison d'osu!, enregistré dans Images/Wallpapers"
                        onClicked: {
                            Settings.save({ wallpaper: "ii" });
                            root.draw("random_osu_wall.sh");
                        }
                    }
                }
            }
        }
    }

    Plate {
        width: parent.width
        place: 1
        title: "Couleurs des applications"

        PickRow {
            name: "Mode"
            value: root.dark
            options: [{ value: false, icon: "light_mode", text: "Clair" }, { value: true, icon: "dark_mode", text: "Sombre" }]
            onPicked: dark => root.repaint(["--mode", dark ? "dark" : "light", "--noswitch"])
        }
        PickRow {
            name: "Palette"
            value: root.options.appearance.palette.type
            options: [
                { value: "auto", text: "Auto" },
                { value: "scheme-content", text: "Fidèle à l'image" },
                { value: "scheme-expressive", text: "Expressive" },
                { value: "scheme-fidelity", text: "Fidélité" },
                { value: "scheme-fruit-salad", text: "Salade de fruits" },
                { value: "scheme-monochrome", text: "Monochrome" },
                { value: "scheme-neutral", text: "Neutre" },
                { value: "scheme-rainbow", text: "Arc-en-ciel" },
                { value: "scheme-tonal-spot", text: "Tons doux" }
            ]
            onPicked: palette => {
                root.options.appearance.palette.type = palette;
                root.repaint(["--noswitch"]);
            }
        }
        SideToggle {
            icon: "contrast"
            name: "Transparence"
            note: lit ? "Les panneaux d'ii laissent voir le fond" : "Panneaux opaques"
            lit: root.options.appearance.transparency.enable
            onToggled: on => root.options.appearance.transparency.enable = on
        }
    }

    Plate {
        width: parent.width
        place: 2
        title: "Barre et écran"

        PickRow {
            name: "Position"
            value: (root.options.bar.bottom ? 1 : 0) | (root.options.bar.vertical ? 2 : 0)
            options: [
                { value: 2, icon: "chevron_left", text: "Gauche" },
                { value: 0, icon: "keyboard_arrow_up", text: "Haut" },
                { value: 1, icon: "keyboard_arrow_down", text: "Bas" },
                { value: 3, icon: "chevron_right", text: "Droite" }
            ]
            onPicked: side => {
                root.options.bar.bottom = (side & 1) !== 0;
                root.options.bar.vertical = (side & 2) !== 0;
            }
        }
        PickRow {
            name: "Style"
            value: root.options.bar.cornerStyle
            options: [{ value: 0, text: "Collée" }, { value: 1, text: "Flottante" }, { value: 2, text: "Rectangle" }]
            onPicked: style => root.options.bar.cornerStyle = style
        }
        PickRow {
            name: "Coins arrondis"
            value: root.options.appearance.fakeScreenRounding
            options: [{ value: 0, text: "Jamais" }, { value: 1, text: "Toujours" }, { value: 2, text: "Sauf en plein écran" }]
            onPicked: corners => root.options.appearance.fakeScreenRounding = corners
        }
    }
}
