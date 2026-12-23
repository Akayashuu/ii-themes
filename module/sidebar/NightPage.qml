import QtQuick
import Quickshell
import qs.services
import qs.modules.common
import qs.modules.kit.core

SidePage {
    id: root
    readonly property var night: Config.options.light.night
    readonly property var display: Brightness.getMonitorForScreen(QsWindow.window?.screen ?? null) ?? null
    readonly property real warmth: Math.max(0, Math.min(1, (6500 - night.colorTemperature) / 5300))
    readonly property bool active: Hyprsunset.temperatureActive

    title: "Veilleuse"
    status: active ? "Allumée" : night.automatic ? `Dès ${night.from}` : "Au repos"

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
            name: "Allumer maintenant"
            note: `${root.night.colorTemperature} K`
            lit: root.active
            onToggled: on => Hyprsunset.toggleTemperature(on)
        }
        SideToggle {
            icon: "night_sight_auto"
            name: "Suivre l'horaire"
            note: `De ${root.night.from} à ${root.night.to}`
            lit: root.night.automatic
            onToggled: on => root.night.automatic = on
        }
    }

    Plate {
        width: parent.width

        SideGauge {
            icon: "local_fire_department"
            name: "Chaleur"
            value: `${root.night.colorTemperature} K`
            ratio: root.warmth
            ink: Tones.blend("#ffd9a0", "#ff7a2e", root.warmth)
            onMoved: ratio => root.night.colorTemperature = Math.round((6500 - ratio * 5300) / 100) * 100
        }
        SideGauge {
            visible: Number.isFinite(root.display?.brightness)
            icon: "wb_sunny"
            name: "Luminosité"
            value: `${Math.round(ratio * 100)} %`
            ratio: root.display?.brightness ?? 0
            onMoved: ratio => root.display.setBrightness(ratio)
        }
        SideGauge {
            icon: "contrast"
            name: "Gamma"
            value: `${Hyprsunset.gamma} %`
            ratio: (Hyprsunset.gamma - Hyprsunset.gammaLowerLimit) / (100 - Hyprsunset.gammaLowerLimit)
            onMoved: ratio => Hyprsunset.setGamma(Math.round(Hyprsunset.gammaLowerLimit + ratio * (100 - Hyprsunset.gammaLowerLimit)))
        }
    }

    Plate {
        width: parent.width
        title: "Anti-éblouissement"
        aside: "expérimental"

        SideToggle {
            icon: "contrast"
            name: "Assombrir l'image"
            note: "Immédiat, mais fausse les couleurs"
            lit: HyprlandAntiFlashbangShader.enabled
            onToggled: on => on ? HyprlandAntiFlashbangShader.enable() : HyprlandAntiFlashbangShader.disable()
        }
        SideToggle {
            icon: "wb_sunny"
            name: "Baisser l'écran"
            note: "Garde les couleurs, réagit plus lentement"
            lit: Config.options.light.antiFlashbang.enable
            onToggled: on => Config.options.light.antiFlashbang.enable = on
        }
    }
}
