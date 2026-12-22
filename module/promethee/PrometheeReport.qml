import QtQuick
import qs.modules.kit.core

QtObject {
    id: root
    readonly property var topApps: Promethee.apps.slice(0, 3)
    readonly property int focusShare: Promethee.trackedSeconds > 0 ? Math.round(Promethee.todaySeconds / Promethee.trackedSeconds * 100) : 0

    readonly property string stateLabel: {
        if (!Promethee.available)
            return "Hors ligne";
        if (Promethee.paused)
            return "En pause";
        return Promethee.session ? "En session" : "Au repos";
    }

    readonly property var reading: ({
        headline: { value: Promethee.session ? Promethee.formatDuration(Promethee.elapsed) : Promethee.hoursMinutes(Promethee.todaySeconds) },
        caption: Promethee.session ? Promethee.session.task || "Session sans titre" : "de focus aujourd'hui",
        dimmed: Promethee.paused,
        warning: false
    })

    readonly property string since: Promethee.session
        ? "depuis %1".arg(Qt.formatTime(new Date(Promethee.session.startedAt), "hh:mm"))
        : `${root.sessionCount} ${root.sessionCount > 1 ? "sessions" : "session"}`

    readonly property string context: {
        if (Promethee.session) {
            const pausedMinutes = Math.floor((Promethee.session.pausedMs ?? 0) / 60000);
            return pausedMinutes > 0 ? "%1 min de pause".arg(pausedMinutes) : "";
        }
        return Promethee.trackedSeconds > 0 ? "%1 % du temps actif".arg(focusShare) : "";
    }

    readonly property int sessionCount: Promethee.today?.sessions ?? 0
    readonly property var facts: {
        const today = { icon: "wb_sunny", label: "Aujourd'hui", value: Promethee.hoursMinutes(Promethee.todaySeconds) };
        const sessions = { icon: "stacks", label: "Sessions", value: `${root.sessionCount} + 1 en cours`, brief: `${root.sessionCount} + 1` };
        const tracked = { icon: "schedule", label: "Suivi", value: Promethee.hoursMinutes(Promethee.trackedSeconds) };
        const streak = { icon: "local_fire_department", label: "Série", value: "%1 jours".arg(Promethee.profile?.streak ?? 0) };
        const rows = Promethee.session ? [today, sessions] : [tracked];
        return Promethee.profile ? [...rows, streak] : rows;
    }

    readonly property string hint: {
        if (!Promethee.available)
            return "Clic pour lancer";
        if (!Promethee.session)
            return "Clic pour démarrer";
        return Promethee.paused ? "Clic : reprise · Long : fin" : "Clic : pause · Long : fin";
    }

    readonly property string notice: {
        if (!Promethee.available)
            return "Promethee n'est pas lancé";
        if (!Promethee.authenticated)
            return "Déconnecté. Ouvre le tableau de bord pour te connecter";
        return topApps.length === 0 ? "Aucune appli suivie aujourd'hui" : "";
    }
}
