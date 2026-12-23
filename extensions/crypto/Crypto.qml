pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.modules.common
import qs.modules.kit.core

Singleton {
    id: root

    property string symbol: "--"
    property string price: ""
    property string percent: ""
    property string trend: ""
    property bool stale: false
    property var series: []
    property var active: null
    property var coins: []
    property var alerts: []
    property var portfolio: null

    readonly property var periods: [Lang.tr("1 h"), Lang.tr("24 h"), Lang.tr("7 d")]

    readonly property bool loading: root.trend.length === 0
    readonly property bool quoted: /\d/.test(root.percent)

    readonly property bool alerting: root.alerts.length > 0

    readonly property real change: root.numeric(root.percent)
    readonly property var vitals: ({
        awake: !root.loading && !root.stale,
        asleep: root.stale,
        level: 0.5 + root.change / 20,
        agitation: 0.1 + Math.abs(root.change) / 8,
        stormy: root.alerting || root.change <= -5,
        hue: Style.trendColor(root.trend)
    })

    function numeric(label) {
        const parsed = parseFloat(String(label).replace(/\s/g, "").replace("\u2212", "-").replace(",", "."));
        return Number.isFinite(parsed) ? parsed : 0;
    }

    function toneOf(label, calm = Style.muted) {
        const change = root.numeric(label);
        return change > 0 ? Style.positive : change < 0 ? Style.alert : calm;
    }

    function splitPrice(label) {
        const [, before, value, after] = String(label).match(/^(\D*)([\d\s.,]*)(.*)$/);
        return { value: value.trim() || label, unit: `${before}${after}`.trim() };
    }

    function changesOf(coin) {
        return [coin.change_1h, coin.change_24h, coin.change_7d];
    }

    function lookUp(query) {
        const wanted = query.trim().toLowerCase();
        return root.coins.find(coin => [coin.symbol, coin.name].some(label => label.toLowerCase() === wanted)) ?? null;
    }

    function command(argv) {
        return Commands.of("crypto", "cryptobar", argv);
    }

    function ingest(payload) {
        root.symbol = payload.symbol ?? "--";
        root.price = payload.price ?? "";
        root.percent = payload.percent ?? "";
        root.coins = payload.coins ?? [];
        root.stale = payload.stale ?? false;
        root.trend = payload.trend ?? "flat";
        root.alerts = payload.alerts ?? [];
        root.portfolio = payload.portfolio ?? null;
        const active = root.coins.find(coin => coin.active) ?? null;
        root.active = active;
        root.series = active?.series ?? [];
    }

    readonly property var idempotentActions: ["refresh", "select"]
    property var pending: []
    property bool acting: false

    function sameAction(left, right) {
        return left.length === right.length && left.every((word, position) => word === right[position]);
    }

    function queue(argv) {
        const last = root.pending[root.pending.length - 1];
        const repeatsLast = last !== undefined && root.sameAction(last, argv);
        if (repeatsLast && root.idempotentActions.includes(argv[0]))
            return root.pending;
        return root.pending.concat([argv]);
    }

    function run(argv) {
        if (root.acting) {
            root.pending = root.queue(argv);
            return;
        }
        root.start(argv);
    }

    function start(argv) {
        root.acting = true;
        actionProc.command = root.command(argv);
        actionProc.running = true;
    }

    function launch(argv) {
        Quickshell.execDetached(root.command(argv));
    }

    function next() { root.run(["next"]); }
    function prev() { root.run(["prev"]); }
    function refresh() { root.run(["refresh"]); }
    function openPopup() { root.launch(["popup"]); }
    function openChart() { root.launch(["chart", "--window"]); }
    function select(index) { root.run(["select", String(index)]); }

    function icon(trend) {
        return trend === "up" ? "trending_up" : trend === "down" ? "trending_down" : "trending_flat";
    }

    function color(trend) {
        if (Style.dressed)
            return trend === "up" ? Style.skin.rise : trend === "down" ? Style.skin.alarm : Style.barDim;
        return trend === "up" ? Appearance.m3colors.m3primary : trend === "down" ? Appearance.colors.colError : Appearance.colors.colOnSurfaceVariant;
    }

    Feed {
        active: Settings.ready
        command: root.command(["bar", "--watch", "--markup", "none"])
        onReceived: message => root.ingest(message)
    }

    Process {
        id: actionProc
        onExited: {
            if (root.pending.length > 0) {
                const [next, ...rest] = root.pending;
                root.pending = rest;
                root.start(next);
                return;
            }
            root.acting = false;
            readProc.running = true;
        }
    }

    Process {
        id: readProc
        command: root.command(["bar", "--markup", "none"])
        stdout: SplitParser {
            onRead: line => root.ingest(JSON.parse(line))
        }
    }
}
