import QtQuick
import qs.modules.kit.core

QtObject {
    id: root
    readonly property var topApps: Promethee.apps.slice(0, 3)
    readonly property int focusShare: Promethee.trackedSeconds > 0 ? Math.round(Promethee.todaySeconds / Promethee.trackedSeconds * 100) : 0

    readonly property string stateLabel: {
        if (!Promethee.available)
            return Lang.tr("Offline");
        if (Promethee.paused)
            return Lang.tr("Paused");
        return Promethee.session ? Lang.tr("In session") : Lang.tr("Resting");
    }

    readonly property var reading: ({
        headline: { value: Promethee.session ? Promethee.formatDuration(Promethee.elapsed) : Promethee.hoursMinutes(Promethee.todaySeconds) },
        caption: Promethee.session ? Promethee.session.task || Lang.tr("Untitled session") : Lang.tr("of focus today"),
        dimmed: Promethee.paused,
        warning: false
    })

    readonly property string since: Promethee.session
        ? Lang.tr("since %1", Qt.formatTime(new Date(Promethee.session.startedAt), "hh:mm"))
        : Lang.many(root.sessionCount, "%1 session", "%1 sessions")

    readonly property string context: {
        if (Promethee.session) {
            const pausedMinutes = Math.floor((Promethee.session.pausedMs ?? 0) / 60000);
            return pausedMinutes > 0 ? Lang.tr("%1 min of break", pausedMinutes) : "";
        }
        return Promethee.trackedSeconds > 0 ? Lang.tr("%1 of active time", Lang.percent(focusShare)) : "";
    }

    readonly property int sessionCount: Promethee.today?.sessions ?? 0
    readonly property var facts: {
        const today = { icon: "wb_sunny", label: Lang.tr("Today"), value: Promethee.hoursMinutes(Promethee.todaySeconds) };
        const sessions = { icon: "stacks", label: Lang.tr("Sessions"), value: Lang.tr("%1 + 1 running", root.sessionCount), brief: `${root.sessionCount} + 1` };
        const tracked = { icon: "schedule", label: Lang.tr("Tracked"), value: Promethee.hoursMinutes(Promethee.trackedSeconds) };
        const streak = { icon: "local_fire_department", label: Lang.tr("Streak"), value: Lang.many(Promethee.profile?.streak ?? 0, "%1 day", "%1 days") };
        const rows = Promethee.session ? [today, sessions] : [tracked];
        return Promethee.profile ? [...rows, streak] : rows;
    }

    readonly property string hint: {
        if (!Promethee.available)
            return Lang.tr("Click to launch");
        if (!Promethee.session)
            return Lang.tr("Click to start");
        return Promethee.paused ? Lang.tr("Click: resume · Hold: stop") : Lang.tr("Click: pause · Hold: stop");
    }

    readonly property string notice: {
        if (!Promethee.available)
            return Lang.tr("Promethee is not running");
        if (!Promethee.authenticated)
            return Lang.tr("Signed out. Open the dashboard to sign in");
        return topApps.length === 0 ? Lang.tr("No app tracked today") : "";
    }
}
