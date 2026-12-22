pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import qs
import qs.services
import qs.modules.kit.clock
import qs.modules.kit.core
import qs.modules.kit.wallpaper

Singleton {
    id: root
    readonly property bool themed: Settings.values.sidebar !== "ii"
    readonly property bool open: GlobalStates.sidebarRightOpen
    readonly property int count: Notifications.list.length
    readonly property bool urgent: Notifications.list.some(isCritical)
    readonly property var relief: root.trafficAt(Clock.time)
    property int beat: 0

    readonly property var vitals: ({
        awake: true,
        asleep: Notifications.silent,
        level: Climate.vitals.level,
        agitation: Climate.vitals.agitation,
        stormy: urgent
    })

    function isCritical(notice) {
        return notice.urgency === NotificationUrgency.Critical.toString();
    }

    function trafficAt(moment) {
        const hours = Array(12).fill(0);
        for (const notice of Notifications.list) {
            const age = Math.floor((Date.now() - notice.time) / 3600000);
            if (age >= 0 && age < 12)
                hours[11 - age]++;
        }
        const busiest = Math.max(4, ...hours);
        return hours.map((amount, hour) => 0.25 + 0.12 * Math.sin(hour * 1.7) + 0.6 * amount / busiest);
    }

    Timer {
        running: root.open && root.themed && Style.animated
        repeat: true
        interval: 90
        onTriggered: root.beat++
    }
}
