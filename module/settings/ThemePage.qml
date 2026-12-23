import QtQuick
import qs.modules.kit.core
import qs.modules.kit.sidebar

Sheet {
    id: root
    readonly property var values: Settings.values
    readonly property var labels: ({ ascii: "ASCII", dvd: "DVD", gpt: "GPT", japan: "Japon", noel: "Noël", space: "Espace", city: "Ville" })
    readonly property var inks: ["#df633a", "#ff5f6d", "#ff8ac4", "#b48cff", "#5b9dff", "#3fd0d4", "#3ecf6e", "#e8c547"]
    readonly property var drawn: values.random.themes
    readonly property bool wholeDraw: drawn.length === 0

    function labelOf(name) {
        return labels[name] ?? name[0].toUpperCase() + name.slice(1);
    }

    function toggleDraw(name) {
        const pool = wholeDraw ? Style.names : drawn;
        const next = pool.includes(name) ? pool.filter(other => other !== name) : [...pool, name];
        if (next.length > 0)
            Settings.save({ random: { themes: next.length === Style.names.length ? [] : next } });
    }

    function toggleMetric(name) {
        const metrics = values.metrics;
        const next = ["ram", "swap", "cpu", "disk"].filter(other => metrics.includes(other) !== (other === name));
        if (next.length > 0)
            Settings.save({ metrics: next });
    }

    Broken {
        width: parent.width
    }

    Plate {
        width: parent.width
        enabled: !Settings.invalid
        title: "Choisir un thème"
        aside: `${Style.names.length} thèmes`

        Grid {
            id: shelf
            readonly property int wide: (parent.width + spacing) / columns - spacing
            width: parent.width
            columns: Math.max(2, Math.floor((width + spacing) / 176))
            spacing: 8

            ThemeCard {
                width: shelf.wide
                label: "Surprise"
                lit: Style.random
                onClicked: Settings.save({ theme: "random" })
                picture: Grid {
                    anchors.fill: parent
                    columns: 3

                    Repeater {
                        model: Style.names.filter((_, index) => index % 3 === 0).slice(0, 9)
                        delegate: Image {
                            required property string modelData
                            width: parent.width / 3
                            height: parent.height / 3
                            asynchronous: true
                            mipmap: true
                            source: Qt.resolvedUrl(`thumbs/${modelData}.png`)
                        }
                    }
                }
            }

            Repeater {
                model: Style.names
                delegate: ThemeCard {
                    required property string modelData
                    width: shelf.wide
                    name: modelData
                    label: root.labelOf(modelData)
                    lit: modelData === root.values.theme || Style.random && modelData === Style.name
                    drawing: Style.random
                    drawn: root.wholeDraw || root.drawn.includes(modelData)
                    onClicked: Settings.save({ theme: modelData })
                    onToggled: root.toggleDraw(modelData)
                }
            }
        }
    }

    Plate {
        width: parent.width
        visible: Style.random
        enabled: !Settings.invalid
        place: 1
        title: "Surprise"
        aside: root.wholeDraw ? "Tirage parmi tous les thèmes" : `Tirage parmi ${root.drawn.length} thèmes`

        PickRow {
            name: "Changer de thème"
            value: root.values.random.every
            options: [
                { value: "popup", text: "À chaque ouverture", hint: "Un nouveau thème après chaque fenêtre de la barre" },
                { value: "hour", text: "Toutes les heures" },
                { value: "day", text: "Tous les jours" }
            ]
            onPicked: every => Settings.save({ random: { every } })
        }
        SideButton {
            visible: !root.wholeDraw
            icon: "shuffle"
            text: "Remettre tous les thèmes dans le tirage"
            onClicked: Settings.save({ random: { themes: [] } })
        }
    }

    Plate {
        width: parent.width
        enabled: !Settings.invalid
        place: 2
        title: "Où l'appliquer"

        PickRow {
            name: "Fond d'écran"
            value: root.values.wallpaper
            options: [
                { value: "theme", text: "Animé" },
                { value: "free", text: "Animé si bureau vide", hint: "Se fige dès qu'une fenêtre est ouverte" },
                { value: "still", text: "Figé" },
                { value: "ii", text: "Mon image" }
            ]
            onPicked: wallpaper => Settings.save({ wallpaper })
        }
        PickRow {
            name: "Barre verticale"
            value: root.values.barLook
            options: [{ value: "theme", text: "Du thème" }, { value: "ii", text: "D'origine" }]
            onPicked: barLook => Settings.save({ barLook })
        }
        PickRow {
            name: "Panneau de droite"
            value: root.values.sidebar
            options: [{ value: "theme", text: "Du thème" }, { value: "ii", text: "D'origine" }]
            onPicked: sidebar => Settings.save({ sidebar })
        }
        PickRow {
            name: "Vue d'ensemble"
            value: root.values.overview
            options: [
                { value: "theme", text: "Du thème" },
                { value: "grid", text: "Grille" },
                { value: "orbit", text: "Orbite" },
                { value: "quest", text: "Quête" },
                { value: "tubes", text: "Tubes" },
                { value: "skyline", text: "Ville" },
                { value: "circuit", text: "Circuit" },
                { value: "ii", text: "D'origine" }
            ]
            onPicked: overview => Settings.save({ overview })
        }
        PickRow {
            name: "Cette fenêtre"
            value: root.values.settings
            options: [
                { value: "theme", text: "Du thème" },
                { value: "ii", text: "D'origine", hint: "Pour revenir : retire \"settings\" de config.json\navec la commande ii-machines edit" }
            ]
            onPicked: settings => Settings.save({ settings })
        }
    }

    Plate {
        width: parent.width
        enabled: !Settings.invalid
        place: 3
        title: "Détails"

        SideToggle {
            icon: "play_arrow"
            name: "Animations"
            note: lit ? "Les décors bougent" : "Les décors sont figés"
            lit: Style.animated
            onToggled: on => Settings.save({ animations: on })
        }
        SideToggle {
            icon: "chat"
            name: "Bouton du panneau de gauche"
            note: lit ? "Visible en haut de la barre" : "Masqué"
            lit: root.values.launcher === true
            onToggled: on => Settings.save({ launcher: on })
        }
        SideGauge {
            visible: Style.dressed
            icon: "swap_horiz"
            name: "Largeur de la barre"
            value: `${root.values.barWidth} px`
            ratio: (root.values.barWidth - 56) / 40
            step: 0.1
            onMoved: ratio => Settings.save({ barWidth: Math.round((56 + ratio * 40) / 4) * 4 })
        }
        PickRow {
            name: "Fenêtre des machines"
            value: root.values.layout
            options: [{ value: "columns", text: "Côte à côte" }, { value: "rows", text: "Empilées" }]
            onPicked: layout => Settings.save({ layout })
        }
        Item {
            width: parent.width
            implicitHeight: metrics.y + metrics.height

            KitLabel {
                id: metricsName
                y: metrics.y === 0 ? 7 : 0
                font.weight: Font.Bold
                color: Style.skin.ink
                text: "Mesures affichées"
            }
            Row {
                id: metrics
                x: parent.width < 520 ? 0 : 170
                y: parent.width < 520 ? 22 : 0
                spacing: 6

                Repeater {
                    model: [{ value: "ram", text: "RAM" }, { value: "swap", text: "Swap" }, { value: "cpu", text: "CPU" }, { value: "disk", text: "Disques" }]
                    delegate: SideButton {
                        required property var modelData
                        text: modelData.text
                        lit: root.values.metrics.includes(modelData.value)
                        onClicked: root.toggleMetric(modelData.value)
                    }
                }
            }
        }
        InkRow {
            inks: root.inks
        }
    }
}
