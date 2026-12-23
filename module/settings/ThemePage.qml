import QtQuick
import qs.modules.kit.core
import qs.modules.kit.sidebar

Sheet {
    id: root
    property string family: ""

    Broken {}

    Panel {
        visible: Style.random
        enabled: !Settings.invalid
        title: "Au hasard"
        note: `Tirage parmi ${Gallery.scope}. Le bouton de chaque vignette ajoute ou retire un thème.`

        PickRow {
            name: "Changer de thème"
            value: Gallery.values.random.every
            options: [
                { value: "popup", text: "À chaque ouverture", hint: "Un nouveau thème après chaque fenêtre de la barre" },
                { value: "hour", text: "Toutes les heures" },
                { value: "day", text: "Tous les jours" }
            ]
            onPicked: every => Settings.save({ random: { every } })
        }
        SideButton {
            visible: !Gallery.wholeDraw
            icon: "shuffle"
            text: "Remettre tous les thèmes dans le tirage"
            onClicked: Settings.save({ random: { themes: [] } })
        }
    }

    Picker {
        width: parent.width
        value: root.family
        options: [
            { value: "", text: `Tous (${Style.names.length})` },
            ...Object.keys(Gallery.families).map(family => ({ value: family, text: family })),
            ...(Gallery.strangers.length > 0 ? [{ value: "Perso", text: "Perso" }] : [])
        ]
        onPicked: family => root.family = family
    }

    Grid {
        id: shelf
        readonly property int wide: (width + spacing) / columns - spacing
        width: parent.width
        enabled: !Settings.invalid
        columns: Math.max(2, Math.floor((width + spacing) / 290))
        spacing: 16

        Repeater {
            model: Gallery.familyOf(root.family)
            delegate: ThemeCard {
                required property string modelData
                width: shelf.wide
                name: modelData
                label: Gallery.labelOf(modelData)
                lit: modelData === Style.name
                drawing: Style.random
                drawn: Gallery.wholeDraw || Gallery.drawn.includes(modelData)
                onClicked: Settings.save({ theme: modelData })
                onToggled: Gallery.toggleDraw(modelData)
            }
        }
    }
}
