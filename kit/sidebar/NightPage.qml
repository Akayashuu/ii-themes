import QtQuick
import Quickshell
import qs.services
import qs.modules.common
import qs.modules.kit.controls
import qs.modules.kit.core

SidePage {
    id: root
    readonly property var night: Config.options.light.night
    readonly property var display: Brightness.getMonitorForScreen(QsWindow.window?.screen ?? null) ?? null
    readonly property real warmth: Math.max(0, Math.min(1, (6500 - night.colorTemperature) / 5300))
    readonly property bool active: Hyprsunset.temperatureActive

    title: Lang.tr("Night light")
    status: active ? Lang.tr("On") : night.automatic ? Lang.tr("From %1", night.from) : Lang.tr("Resting")

    Plate {
        width: parent.width

        NightDial {
            width: parent.width
            opacity: root.night.automatic ? 1 : 0.4
            enabled: root.night.automatic
            from: root.night.from
            to: root.night.to
            warmth: root.warmth
            lit: root.active
            onRescheduled: (from, to) => {
                root.night.from = from;
                root.night.to = to;
            }
        }
        SideToggle {
            icon: "bedtime"
            name: Lang.tr("Turn on now")
            note: `${root.night.colorTemperature} K`
            lit: root.active
            onToggled: on => Hyprsunset.toggleTemperature(on)
        }
        SideToggle {
            icon: "night_sight_auto"
            name: Lang.tr("Follow the schedule")
            note: Lang.tr("From %1 to %2", root.night.from, root.night.to)
            lit: root.night.automatic
            onToggled: on => root.night.automatic = on
        }
    }

    Plate {
        width: parent.width

        KitSlider {
            icon: "local_fire_department"
            name: Lang.tr("Warmth")
            value: `${root.night.colorTemperature} K`
            ratio: root.warmth
            ink: Tones.blend("#ffd9a0", "#ff7a2e", root.warmth)
            onMoved: ratio => root.night.colorTemperature = Math.round((6500 - ratio * 5300) / 100) * 100
        }
        KitSlider {
            visible: Number.isFinite(root.display?.brightness)
            icon: "wb_sunny"
            name: Lang.tr("Brightness")
            value: Lang.percent(Math.round(ratio * 100))
            ratio: root.display?.brightness ?? 0
            onMoved: ratio => root.display.setBrightness(ratio)
        }
        KitSlider {
            icon: "contrast"
            name: Lang.tr("Gamma")
            value: Lang.percent(Hyprsunset.gamma)
            ratio: (Hyprsunset.gamma - Hyprsunset.gammaLowerLimit) / (100 - Hyprsunset.gammaLowerLimit)
            onMoved: ratio => Hyprsunset.setGamma(Math.round(Hyprsunset.gammaLowerLimit + ratio * (100 - Hyprsunset.gammaLowerLimit)))
        }
    }

    Plate {
        width: parent.width
        title: Lang.tr("Anti-flashbang")
        aside: Lang.tr("experimental")

        SideToggle {
            icon: "contrast"
            name: Lang.tr("Darken the picture")
            note: Lang.tr("Immediate, but alters the colours")
            lit: HyprlandAntiFlashbangShader.enabled
            onToggled: on => on ? HyprlandAntiFlashbangShader.enable() : HyprlandAntiFlashbangShader.disable()
        }
        SideToggle {
            icon: "wb_sunny"
            name: Lang.tr("Dim the screen")
            note: Lang.tr("Keeps the colours, reacts more slowly")
            lit: Config.options.light.antiFlashbang.enable
            onToggled: on => Config.options.light.antiFlashbang.enable = on
        }
    }
}
