import QtQuick
import qs.modules.kit.controls
import qs.modules.kit.core
import qs.modules.kit.sidebar

Sheet {
    id: root
    readonly property var values: Settings.values
    readonly property var inks: ["#df633a", "#ff5f6d", "#ff8ac4", "#b48cff", "#5b9dff", "#3fd0d4", "#3ecf6e", "#e8c547"]

    readonly property var looks: [{ value: "theme", text: Lang.tr("From the theme") }, { value: "ii", text: Lang.tr("Original") }]

    function toggleMetric(name) {
        const next = ["ram", "swap", "cpu", "disk"].filter(other => values.metrics.includes(other) !== (other === name));
        if (next.length > 0)
            Settings.save({ metrics: next });
    }

    Broken {}

    Panel {
        enabled: !Settings.invalid
        title: Lang.tr("Where the theme applies")
        note: Lang.tr("Each element can follow the theme or keep its original look.")

        PickRow {
            name: Lang.tr("Wallpaper")
            value: root.values.wallpaper
            options: [
                { value: "theme", text: Lang.tr("Animated") },
                { value: "free", text: Lang.tr("Animated on an empty desktop"), hint: Lang.tr("Freezes as soon as a window is open") },
                { value: "still", text: Lang.tr("Still") },
                { value: "ii", text: Lang.tr("My picture") }
            ]
            onPicked: wallpaper => Settings.save({ wallpaper })
        }
        PickRow {
            name: Lang.tr("Bar")
            value: root.values.barLook
            options: [
                { value: "theme", text: Lang.tr("From the theme") },
                { value: "strip", text: Lang.tr("Strip") },
                { value: "islands", text: Lang.tr("Islands") },
                { value: "horizon", text: Lang.tr("Horizon"), hint: Lang.tr("Melted into the wallpaper") },
                { value: "capsule", text: Lang.tr("Capsule") },
                { value: "ii", text: Lang.tr("Original") }
            ]
            onPicked: barLook => Settings.save({ barLook })
        }
        PickRow {
            name: Lang.tr("Panels")
            value: root.values.panelLook
            options: [
                { value: "theme", text: Lang.tr("From the theme") },
                { value: "strip", text: Lang.tr("Strip") },
                { value: "islands", text: Lang.tr("Islands") },
                { value: "horizon", text: Lang.tr("Horizon") },
                { value: "capsule", text: Lang.tr("Capsule") }
            ]
            onPicked: panelLook => Settings.save({ panelLook })
        }
        PickRow {
            name: Lang.tr("Right panel")
            value: root.values.sidebar
            options: root.looks
            onPicked: sidebar => Settings.save({ sidebar })
        }
        PickRow {
            name: Lang.tr("Overview")
            value: root.values.overview
            options: [
                { value: "theme", text: Lang.tr("From the theme") },
                { value: "grid", text: Lang.tr("Grid") },
                { value: "orbit", text: Lang.tr("Orbit") },
                { value: "quest", text: Lang.tr("Quest") },
                { value: "tubes", text: Lang.tr("Tubes") },
                { value: "skyline", text: Lang.tr("City") },
                { value: "circuit", text: Lang.tr("Circuit") },
                { value: "ii", text: Lang.tr("Original") }
            ]
            onPicked: overview => Settings.save({ overview })
        }
        Repeater {
            model: Surfaces.declared
            delegate: PickRow {
                required property var modelData
                name: Lang.tr(modelData.title)
                value: Surfaces.lookOf(modelData.name)
                options: root.looks
                onPicked: look => Surfaces.choose(modelData.name, look)
            }
        }
        PickRow {
            name: Lang.tr("This window")
            value: root.values.settings
            options: [
                { value: "theme", text: Lang.tr("From the theme") },
                { value: "ii", text: Lang.tr("Original"), hint: Lang.tr("To come back: remove \"settings\" from config.json\nwith the command ii-themes edit") }
            ]
            onPicked: settings => Settings.save({ settings })
        }
    }

    Panel {
        enabled: !Settings.invalid
        title: Lang.tr("Colour and motion")

        InkRow {
            inks: root.inks
        }
        SideToggle {
            icon: "play_arrow"
            name: Lang.tr("Animations")
            note: lit ? Lang.tr("The scenes move") : Lang.tr("The scenes are still")
            lit: Style.animated
            onToggled: on => Settings.save({ animations: on })
        }
    }

    Panel {
        enabled: !Settings.invalid
        title: Lang.tr("Bar")

        KitSlider {
            visible: Style.dressed && Style.vertical
            icon: "swap_horiz"
            name: Lang.tr("Width of the bar")
            value: `${root.values.barWidth} px`
            ratio: (root.values.barWidth - 56) / 40
            step: 0.1
            onMoved: ratio => Settings.save({ barWidth: Math.round((56 + ratio * 40) / 4) * 4 })
        }
        SideToggle {
            icon: "chat"
            name: Lang.tr("Left panel button")
            note: lit ? Lang.tr("Visible at the top of the bar") : Lang.tr("Hidden")
            lit: root.values.launcher === true
            onToggled: on => Settings.save({ launcher: on })
        }
    }

    Panel {
        enabled: !Settings.invalid
        title: Lang.tr("Machines window")
        note: Lang.tr("The one that opens when you hover the readings in the bar.")

        PickRow {
            name: Lang.tr("Layout")
            value: root.values.layout
            options: [{ value: "columns", text: Lang.tr("Side by side") }, { value: "rows", text: Lang.tr("Stacked") }]
            onPicked: layout => Settings.save({ layout })
        }
        Field {
            name: Lang.tr("Readings shown")

            Repeater {
                model: [{ value: "ram", text: "RAM" }, { value: "swap", text: "Swap" }, { value: "cpu", text: "CPU" }, { value: "disk", text: Lang.tr("Disks") }]
                delegate: KitButton {
                    required property var modelData
                    text: modelData.text
                    lit: root.values.metrics.includes(modelData.value)
                    onClicked: root.toggleMetric(modelData.value)
                }
            }
        }
    }
}
