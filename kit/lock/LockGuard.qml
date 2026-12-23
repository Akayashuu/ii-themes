import QtQuick
import Quickshell.Services.SystemTray
import qs.modules.common
import qs.modules.common.functions
import qs.modules.common.panels.lock
import qs.modules.ii.bar
import qs.modules.kit.controls
import qs.modules.kit.core
import qs.services

Item {
    id: root
    required property var context
    readonly property var exits: [
        { icon: "power_settings_new", hint: Lang.tr("Shut down"), action: LockContext.ActionEnum.Poweroff },
        { icon: "restart_alt", hint: Lang.tr("Restart"), action: LockContext.ActionEnum.Reboot }
    ]
    readonly property var wanted: exits.find(exit => exit.action === context.targetAction) ?? null

    implicitHeight: 30

    function leave(action) {
        if (!Config.options.lock.security.requirePasswordToPower) {
            context.unlocked(action);
        } else if (context.targetAction === action) {
            context.resetTargetAction();
        } else {
            context.targetAction = action;
            context.shouldReFocus();
        }
    }

    Row {
        anchors.verticalCenter: parent.verticalCenter
        spacing: 16

        LockFact {
            icon: "account_circle"
            text: SystemInfo.username
        }
        LockFact {
            icon: "keyboard"
            text: HyprlandXkb.currentLayoutCode
        }
        LockFact {
            icon: Battery.isCharging ? "battery_charging_full" : "battery_full"
            text: Battery.available ? Lang.percent(Math.round(Battery.percentage * 100)) : ""
            tone: Battery.isLowAndNotCharging ? Style.skin.alarm : Style.skin.ink
        }
        SysTray {
            anchors.verticalCenter: parent.verticalCenter
            visible: pinnedItems.length > 0
            showSeparator: false
            showOverflowMenu: false
            pinnedItems: SystemTray.items.values.filter(item => item.id === "Fcitx")
        }
    }

    Row {
        anchors.right: parent.right
        spacing: 6

        KitButton {
            icon: "dark_mode"
            hint: Lang.tr("Sleep")
            lively: false
            onClicked: Session.suspend()
        }
        Repeater {
            model: root.exits
            delegate: KitButton {
                required property var modelData
                icon: modelData.icon
                hint: modelData.hint
                lit: root.wanted === modelData
                lively: false
                onClicked: root.leave(modelData.action)
            }
        }
    }
}
