import QtQuick
import qs.modules.kit.core
import qs.modules.kit.sidebar

Sheet {
    id: root
    property string group: ""

    Broken {}

    Panel {
        visible: Lottery.active
        enabled: !Settings.invalid
        title: Lang.tr("Random")
        note: Lang.tr("Draws among %1. The button on each card adds or removes a theme.", Gallery.scope)

        PickRow {
            name: Lang.tr("Change the theme")
            value: Gallery.values.random.every
            options: [
                { value: "popup", text: Lang.tr("At each opening"), hint: Lang.tr("A new theme after each bar window") },
                { value: "hour", text: Lang.tr("Every hour") },
                { value: "day", text: Lang.tr("Every day") }
            ]
            onPicked: every => Settings.save({ random: { every } })
        }
        SideButton {
            visible: !Gallery.wholeDraw
            icon: "shuffle"
            text: Lang.tr("Put all the themes back in the draw")
            onClicked: Settings.save({ random: { themes: [] } })
        }
    }

    Picker {
        width: parent.width
        value: root.group
        options: [
            { value: "", text: Lang.tr("All (%1)", Themes.names.length) },
            ...Themes.groups.map(group => ({ value: group, text: Lang.tr(group) }))
        ]
        onPicked: group => root.group = group
    }

    Grid {
        id: shelf
        readonly property int wide: (width + spacing) / columns - spacing
        width: parent.width
        enabled: !Settings.invalid
        columns: Math.max(2, Math.floor((width + spacing) / 290))
        spacing: 16

        Repeater {
            model: root.group === "" ? Themes.names : Themes.inGroup(root.group)
            delegate: ThemeCard {
                required property string modelData
                width: shelf.wide
                name: modelData
                label: Themes.titleOf(modelData)
                lit: modelData === Style.name
                drawing: Lottery.active
                drawn: Gallery.wholeDraw || Gallery.drawn.includes(modelData)
                onClicked: Settings.save({ theme: modelData })
                onToggled: Gallery.toggleDraw(modelData)
            }
        }
    }
}
