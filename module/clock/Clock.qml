pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.modules.kit.core
import qs.services

Singleton {
    id: root
    readonly property var language: Qt.locale("fr_FR")
    readonly property date now: ticking.date
    readonly property string time: Qt.formatTime(now, "hh:mm")
    readonly property string seconds: Qt.formatTime(now, "ss")
    readonly property string today: Qt.formatDate(now, "yyyy-MM-dd")
    readonly property string weekday: capitalised(language.toString(now, "dddd"))
    readonly property string dayMonth: language.toString(now, "d MMMM")
    readonly property string month: capitalised(language.toString(now, "MMMM yyyy"))
    readonly property real dayRatio: (now.getHours() * 60 + now.getMinutes()) / 1440
    readonly property int week: weekOf(today)
    readonly property int dayOfYear: dayNumber(today) - dayNumber(`${today.slice(0, 4)}-01-01`) + 1
    readonly property real moonAge: ((dayNumber(today) + 0.5 - 10962.76) % 29.530588) / 29.530588
    readonly property string moon: moonOf(moonAge)
    readonly property var weeks: monthOf(today)
    readonly property var tasks: Todo.list.filter(task => !task.done).map(task => task.content)
    readonly property int uptime: Math.floor(Number(boot.text().split(" ")[0] ?? 0) / 60)
    readonly property string uptimeLabel: spell(uptime)
    readonly property var daylight: Array.from({ length: 24 }, (unused, hour) => 0.08 + 0.84 * Math.pow(0.5 - 0.5 * Math.cos(hour / 23 * 2 * Math.PI), 1.4))

    readonly property var vitals: ({
        awake: true,
        asleep: false,
        level: root.dayRatio,
        agitation: 0.3,
        stormy: false
    })

    readonly property var facts: [
        { icon: "date_range", label: "Semaine", value: `${week}` },
        { icon: "dark_mode", label: "Lune", value: moon },
        { icon: "power_settings_new", label: "Allumé", value: uptimeLabel }
    ]

    function capitalised(text) {
        return text.charAt(0).toUpperCase() + text.slice(1);
    }

    function dayNumber(stamp) {
        const [year, month, day] = stamp.split("-").map(Number);
        return Math.round(Date.UTC(year, month - 1, day) / 86400000);
    }

    function weekOf(stamp) {
        const thursday = dayNumber(stamp) - (dayNumber(stamp) + 3) % 7 + 3;
        const year = new Date(thursday * 86400000).getUTCFullYear();
        return Math.floor((thursday - dayNumber(`${year}-01-01`)) / 7) + 1;
    }

    function moonOf(age) {
        const phases = ["Nouvelle", "Croissant", "1er quart.", "Gibbeuse", "Pleine", "Gibbeuse", "Dern. quart.", "Croissant"];
        return phases[Math.round(age * 8) % 8];
    }

    function monthOf(stamp, marked = stamp) {
        const [year, month] = stamp.split("-").map(Number);
        const first = dayNumber(`${year}-${month}-1`);
        const start = first - (first + 3) % 7;
        const length = new Date(Date.UTC(year, month, 0)).getUTCDate();
        const rows = Math.ceil((first - start + length) / 7);
        return Array.from({ length: rows }, (unusedWeek, row) => Array.from({ length: 7 }, (unusedDay, column) => {
            const number = start + row * 7 + column;
            return {
                day: new Date(number * 86400000).getUTCDate(),
                inside: number >= first && number < first + length,
                current: number === dayNumber(marked),
                weekend: column > 4
            };
        }));
    }

    function spell(minutes) {
        const days = Math.floor(minutes / 1440);
        const hours = Math.floor(minutes % 1440 / 60);
        if (days > 0)
            return `${days} j ${hours} h`;
        return hours > 0 ? `${hours} h ${String(minutes % 60).padStart(2, "0")}` : `${minutes} min`;
    }

    onTimeChanged: boot.reload()

    SystemClock {
        id: ticking
        enabled: Style.openPopups > 0
        precision: SystemClock.Seconds
    }

    FileView {
        id: boot
        path: "/proc/uptime"
        blockLoading: true
    }
}
