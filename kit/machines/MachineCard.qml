import QtQuick
import QtQuick.Layouts
import qs.modules.kit.core

ColumnLayout {
    id: root
    required property var machine
    required property bool active
    spacing: 14

    Machine {
        id: source
        spec: root.machine
        active: root.active
    }

    RowLayout {
        Layout.fillWidth: true

        KitPill {
            KitIcon {
                iconSize: 15
                color: source.online ? Style.accent : Style.muted
                name: source.icon
            }
            KitLabel {
                font.weight: Font.Medium
                color: source.online ? Style.text : Style.muted
                text: source.name
            }
        }
        Item {
            Layout.fillWidth: true
        }
        KitIcon {
            visible: source.batteryVisible || source.unreachable
            iconSize: 15
            color: Style.muted
            name: source.unreachable ? "cloud_off" : source.battery?.charging ? "battery_charging_full" : "battery_full"
        }
        KitLabel {
            visible: text !== ""
            font.pixelSize: 12
            color: Style.muted
            text: source.status
        }
    }

    KitScene {
        module: "machines"
        borrowed: root.machine.scene ?? ""
        vitals: source.vitals
    }

    KitHero {
        visible: source.gauges.length > 0
        Layout.fillWidth: true
        reading: source.read(source.gauges[0] ?? "ram")
    }

    Repeater {
        model: source.gauges.slice(1)
        delegate: KitGauge {
            required property string modelData
            Layout.fillWidth: true
            reading: source.read(modelData)
        }
    }

    KitBox {
        visible: source.disks.length > 0
        Layout.fillWidth: true

        KitLabel {
            caps: true
            text: source.disks.length > 1 ? Lang.tr("Disks") : Lang.tr("Disk")
        }
        Repeater {
            model: source.disks
            delegate: KitGauge {
                required property var modelData
                Layout.fillWidth: true
                caps: false
                reading: modelData
            }
        }
        KitLabel {
            visible: source.disks.length === 1 && text !== ""
            Layout.topMargin: -4
            font.pixelSize: 12
            color: Style.muted
            text: source.disks.length === 1 ? source.disks[0].details : ""
        }
    }
}
