pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.modules.kit.core
import qs.services

Singleton {
    id: root

    readonly property string socketPath: {
        const configured = Settings.option("promethee", "socket");
        if (configured.length > 0)
            return configured;
        const runtime = Quickshell.env("XDG_RUNTIME_DIR") || `/run/user/${Quickshell.env("UID")}`;
        return `${runtime}/promethee/control.sock`;
    }

    readonly property string binary: {
        const configured = Settings.option("promethee", "binary");
        return configured.length > 0 ? configured : `${Quickshell.env("HOME")}/.local/bin/promethee`;
    }

    readonly property bool available: root.live
    property bool live: false
    property bool authenticated: false
    property var profile: null
    property var session: null
    property var today: ({ sessions: 0, seconds: 0 })
    property var window: null
    property var history: []
    property var apps: []
    property int trackedSeconds: 0

    readonly property bool running: root.session !== null && !root.session.pauseStartedAt
    readonly property bool paused: root.session !== null && !!root.session.pauseStartedAt

    property int elapsed: 0

    readonly property int todaySeconds: (root.today?.seconds ?? 0) + root.elapsed

    readonly property string summary: {
        if (!root.available)
            return Translation.tr("off");
        return root.session ? root.formatDuration(root.elapsed) : root.formatShort(root.todaySeconds);
    }

    readonly property int levelStepXp: 100
    readonly property int xpPerMinute: 10
    readonly property var level: root.levelProgress(root.profile?.totalXp ?? 0)

    readonly property var vitals: ({
        awake: root.available && !root.paused,
        asleep: !root.available || root.paused,
        level: root.profile ? root.level.ratio : 0.4,
        agitation: root.running ? 0.6 : 0.12,
        stormy: root.available && !root.authenticated
    })

    signal failed(string reason)

    function levelFromXp(totalXp) {
        let level = 1;
        while (level < 1000 && root.xpAtLevelStart(level + 1) <= totalXp)
            level += 1;
        return level;
    }

    function xpAtLevelStart(level) {
        const completed = Math.max(1, level) - 1;
        return completed * (completed + 1) / 2 * root.levelStepXp;
    }

    function levelProgress(totalXp) {
        const xp = Math.max(0, totalXp ?? 0);
        const level = root.levelFromXp(xp);
        const into = xp - root.xpAtLevelStart(level);
        const span = level * root.levelStepXp;
        return {
            level: level,
            into: into,
            span: span,
            ratio: Math.min(1, into / span),
            minutesLeft: Math.max(1, Math.ceil(Math.max(0, span - into) / root.xpPerMinute))
        };
    }

    function hoursMinutes(seconds) {
        const total = Math.max(0, Math.floor(seconds));
        const h = Math.floor(total / 3600);
        const m = Math.floor((total % 3600) / 60);
        return h > 0 ? `${h}h ${m}m` : `${m}m`;
    }

    function grouped(value) {
        return Number(value ?? 0).toLocaleString(Qt.locale(), "f", 0);
    }

    function formatDuration(seconds) {
        const total = Math.max(0, Math.floor(seconds));
        const h = Math.floor(total / 3600);
        const m = Math.floor((total % 3600) / 60);
        const s = total % 60;
        const pad = n => String(n).padStart(2, "0");
        return h > 0 ? `${h}:${pad(m)}:${pad(s)}` : `${m}:${pad(s)}`;
    }

    function formatShort(seconds) {
        const total = Math.max(0, Math.floor(seconds));
        const h = Math.floor(total / 3600);
        const m = Math.floor((total % 3600) / 60);
        return h > 0 ? `${h} h ${String(m).padStart(2, "0")}` : `${m} min`;
    }

    function formatCompact(seconds) {
        const total = Math.max(0, Math.floor(seconds));
        const h = Math.floor(total / 3600);
        const m = Math.floor((total % 3600) / 60);
        return h > 0 ? `${h}h${String(m).padStart(2, "0")}` : `${m}m`;
    }

    function recomputeElapsed() {
        if (!root.session || !root.session.startedAt) {
            root.elapsed = 0;
            return;
        }
        const started = root.session.startedAt;
        const until = root.session.pauseStartedAt ?? Date.now();
        root.elapsed = Math.max(0, Math.floor((until - started - (root.session.pausedMs ?? 0)) / 1000));
    }

    property var pending: ({})
    property int nextId: 1

    function call(channel, args, callback) {
        if (!root.live) {
            if (callback)
                callback(false, null);
            return;
        }
        const id = root.nextId++;
        if (callback)
            root.pending[id] = callback;
        root.socket.write(`${JSON.stringify({ id: id, channel: channel, args: args ?? [] })}\n`);
        root.socket.flush();
    }

    function ingest(line) {
        const trimmed = line.trim();
        if (trimmed.length === 0)
            return;
        let payload;
        try {
            payload = JSON.parse(trimmed);
        } catch (e) {
            return;
        }
        root.live = true;

        if (payload.event === "state") {
            root.apply(payload.state);
            return;
        }

        const callback = root.pending[payload.id];
        if (callback) {
            delete root.pending[payload.id];
            callback(payload.ok === true, payload.data ?? null);
        }
        if (payload.ok === false && payload.error)
            root.failed(payload.error);
    }

    function apply(state) {
        if (!state)
            return;
        root.authenticated = state.authenticated ?? false;
        root.profile = state.profile ?? null;
        root.session = state.session ?? null;
        root.today = state.today ?? { sessions: 0, seconds: 0 };
        root.window = state.window ?? null;
        root.history = state.history ?? [];
        root.apps = state.apps ?? [];
        root.trackedSeconds = state.trackedSeconds ?? 0;
        root.recomputeElapsed();
    }

    function reset() {
        root.live = false;
        root.authenticated = false;
        root.profile = null;
        root.session = null;
        root.today = { sessions: 0, seconds: 0 };
        root.window = null;
        root.history = [];
        root.apps = [];
        root.trackedSeconds = 0;
        root.elapsed = 0;
        root.pending = {};
    }

    function start(task) {
        root.call("session:start", [task && task.length > 0 ? task : null]);
    }

    function stop() {
        root.call("session:end", [], (ok, data) => {
            const session = ok ? (data?.session ?? null) : null;
            if (!session)
                return;
            root.call("window:openSessionComplete", [{
                task: session.task || "Session",
                durationSeconds: session.durationSeconds || 0,
                xpEarned: session.xpEarned || 0,
                multiplier: session.multiplier,
                streakBonus: session.streakBonus,
                depthBonus: session.depthBonus,
                currentStreak: session.currentStreak,
                sessionId: session.id,
                sessionInsight: session.sessionInsight,
                signalSummary: session.signalSummary,
                endReason: session.endReason,
                idleTimeoutSec: session.idleTimeoutSec
            }]);
            root.focusAttempts = 0;
            focusTimer.restart();
        });
    }

    function pause() {
        root.call("session:pause", []);
    }

    function resume() {
        root.call("session:resume", []);
    }

    function toggle() {
        if (!root.session)
            root.start("");
        else if (root.paused)
            root.resume();
        else
            root.pause();
    }

    function showDashboard() {
        root.call("window:showDashboard", []);
        focusAttempts = 0;
        focusTimer.restart();
    }

    property int focusAttempts: 0

    function focusWindow() {
        for (const toplevel of ToplevelManager.toplevels.values) {
            if (toplevel.appId === "promethee") {
                toplevel.activate();
                return true;
            }
        }
        return false;
    }

    Timer {
        id: focusTimer
        interval: 120
        repeat: true
        onTriggered: {
            root.focusAttempts += 1;
            if (root.focusWindow() || root.focusAttempts > 12)
                focusTimer.stop();
        }
    }

    function launch() {
        launchProc.command = [root.binary];
        launchProc.running = true;
    }

    function activate() {
        if (root.available)
            root.showDashboard();
        else
            root.launch();
    }

    readonly property var socket: socketLoader.item

    Loader {
        id: socketLoader
        active: true
        sourceComponent: Component {
            Socket {
                path: root.socketPath
                connected: true

                parser: SplitParser {
                    splitMarker: "\n"
                    onRead: data => root.ingest(data)
                }

                onConnectionStateChanged: {
                    if (!connected)
                        root.reset();
                }
            }
        }
    }

    Timer {
        id: retryTimer
        running: !root.live
        interval: 3000
        repeat: true
        onTriggered: {
            socketLoader.active = false;
            socketLoader.active = true;
        }
    }

    Timer {
        running: root.running
        interval: 1000
        repeat: true
        onTriggered: root.recomputeElapsed()
    }

    Process {
        id: launchProc
    }
}
