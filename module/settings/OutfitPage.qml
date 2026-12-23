import QtQuick
import qs.modules.kit.core
import qs.modules.kit.sidebar

Sheet {
    id: root
    readonly property var values: Settings.values
    readonly property var inks: ["#df633a", "#ff5f6d", "#ff8ac4", "#b48cff", "#5b9dff", "#3fd0d4", "#3ecf6e", "#e8c547"]

    function toggleMetric(name) {
        const next = ["ram", "swap", "cpu", "disk"].filter(other => values.metrics.includes(other) !== (other === name));
        if (next.length > 0)
            Settings.save({ metrics: next });
    }

    Broken {}

    Panel {
        enabled: !Settings.invalid
        title: "Où appliquer le thème"
        note: "Chaque élément peut suivre le thème ou garder son apparence d'origine."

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

    Panel {
        enabled: !Settings.invalid
        title: "Couleur et mouvement"

        InkRow {
            inks: root.inks
        }
        SideToggle {
            icon: "play_arrow"
            name: "Animations"
            note: lit ? "Les décors bougent" : "Les décors sont figés"
            lit: Style.animated
            onToggled: on => Settings.save({ animations: on })
        }
    }

    Panel {
        enabled: !Settings.invalid
        title: "Barre"

        SideGauge {
            visible: Style.dressed
            icon: "swap_horiz"
            name: "Largeur de la barre"
            value: `${root.values.barWidth} px`
            ratio: (root.values.barWidth - 56) / 40
            step: 0.1
            onMoved: ratio => Settings.save({ barWidth: Math.round((56 + ratio * 40) / 4) * 4 })
        }
        SideToggle {
            icon: "chat"
            name: "Bouton du panneau de gauche"
            note: lit ? "Visible en haut de la barre" : "Masqué"
            lit: root.values.launcher === true
            onToggled: on => Settings.save({ launcher: on })
        }
    }

    Panel {
        enabled: !Settings.invalid
        title: "Fenêtre des machines"
        note: "Celle qui s'ouvre au survol des mesures dans la barre."

        PickRow {
            name: "Disposition"
            value: root.values.layout
            options: [{ value: "columns", text: "Côte à côte" }, { value: "rows", text: "Empilées" }]
            onPicked: layout => Settings.save({ layout })
        }
        Field {
            name: "Mesures affichées"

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
}
