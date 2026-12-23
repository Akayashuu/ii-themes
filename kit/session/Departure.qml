import QtQuick
import qs.modules.common.functions
import qs.modules.kit.core
import qs.services

Item {
    id: root
    property int chosen: 0
    property int pointed: -1
    property bool leaving: false
    readonly property int farewell: Style.animated ? 1100 : 0
    readonly property int breadth: choices.length / 2
    readonly property var choice: choices[pointed < 0 || leaving ? chosen : pointed]
    readonly property var choices: [
        { icon: "lock", title: Lang.tr("Lock"), depart: () => Session.lock() },
        { icon: "dark_mode", title: Lang.tr("Sleep"), depart: () => Session.suspend() },
        { icon: "logout", title: Lang.tr("Logout"), depart: () => Session.logout() },
        { icon: "browse_activity", title: Lang.tr("Task Manager"), depart: () => Session.launchTaskManager() },
        { icon: "downloading", title: Lang.tr("Hibernate"), depart: () => Session.hibernate() },
        { icon: "power_settings_new", title: Lang.tr("Shutdown"), depart: () => Session.poweroff() },
        { icon: "restart_alt", title: Lang.tr("Reboot"), depart: () => Session.reboot() },
        { icon: "settings_applications", title: Lang.tr("Reboot to firmware settings"), depart: () => Session.rebootToFirmware() }
    ]
    readonly property var warnings: [
        SessionWarnings.downloadRunning ? Lang.tr("There might be a download in progress. Check your Downloads folder.") : "",
        SessionWarnings.packageManagerRunning ? Lang.tr("Your package manager is running") : ""
    ].filter(warning => warning !== "")

    signal steered(int steps)
    signal closed()

    function steer(steps) {
        if (leaving)
            return;
        chosen = (chosen + steps + choices.length) % choices.length;
        steered(steps);
    }

    function leave(index) {
        if (leaving)
            return;
        chosen = index;
        leaving = true;
        grace.restart();
    }

    function cancel() {
        if (!leaving) {
            closed();
            return;
        }
        grace.stop();
        leaving = false;
    }

    Timer {
        id: grace
        interval: root.farewell
        onTriggered: {
            root.choices[root.chosen].depart();
            root.closed();
        }
    }
}
