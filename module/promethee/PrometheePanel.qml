import QtQuick
import QtQuick.Layouts
import qs.modules.kit.core
import qs.services

KitPanel {
    id: root
    readonly property var topApps: Promethee.apps.slice(0, 3)
    readonly property int focusShare: Promethee.trackedSeconds > 0 ? Math.round(Promethee.todaySeconds / Promethee.trackedSeconds * 100) : 0

    readonly property string stateLabel: {
        if (!Promethee.available)
            return Translation.tr("Offline");
        if (Promethee.paused)
            return Translation.tr("Paused");
        return Promethee.session ? Translation.tr("In session") : Translation.tr("Not in session");
    }

    readonly property var reading: ({
        headline: { value: Promethee.session ? Promethee.formatDuration(Promethee.elapsed) : Promethee.hoursMinutes(Promethee.todaySeconds) },
        caption: Promethee.session ? Promethee.session.task || Translation.tr("Untitled session") : Translation.tr("of focus today"),
        dimmed: Promethee.paused,
        warning: false
    })

    readonly property string since: Promethee.session
        ? Translation.tr("since %1").arg(Qt.formatTime(new Date(Promethee.session.startedAt), "hh:mm"))
        : Translation.tr("%1 sessions").arg(Promethee.today?.sessions ?? 0)

    readonly property string context: {
        if (Promethee.session) {
            const pausedMinutes = Math.floor((Promethee.session.pausedMs ?? 0) / 60000);
            return pausedMinutes > 0 ? Translation.tr("%1 min paused").arg(pausedMinutes) : "";
        }
        return Promethee.trackedSeconds > 0 ? Translation.tr("%1% of active time").arg(focusShare) : "";
    }

    readonly property var facts: {
        const today = { icon: "wb_sunny", label: Translation.tr("Today"), value: Promethee.hoursMinutes(Promethee.todaySeconds) };
        const sessions = { icon: "stacks", label: Translation.tr("Sessions"), value: Translation.tr("%1 + 1 running").arg(Promethee.today?.sessions ?? 0) };
        const tracked = { icon: "schedule", label: Translation.tr("Tracked"), value: Promethee.hoursMinutes(Promethee.trackedSeconds) };
        const streak = { icon: "local_fire_department", label: Translation.tr("Streak"), value: Translation.tr("%1 days").arg(Promethee.profile?.streak ?? 0) };
        const rows = Promethee.session ? [today, sessions] : [tracked];
        return Promethee.profile ? [...rows, streak] : rows;
    }

    readonly property string hint: {
        if (!Promethee.available)
            return Translation.tr("Click to launch");
        if (!Promethee.session)
            return Translation.tr("Click to start");
        return Promethee.paused ? Translation.tr("Click resume · Hold end") : Translation.tr("Click pause · Hold end");
    }

    readonly property string notice: {
        if (!Promethee.available)
            return Translation.tr("Promethee is not running");
        if (!Promethee.authenticated)
            return Translation.tr("Not signed in. Open the dashboard to sign in");
        return topApps.length === 0 ? Translation.tr("No app time tracked yet today") : "";
    }

    implicitWidth: 300
    implicitHeight: content.implicitHeight

    ColumnLayout {
        id: content
        anchors.fill: parent
        spacing: 0

        ColumnLayout {
            Layout.fillWidth: true
            Layout.margins: 14
            Layout.bottomMargin: 12
            spacing: 12

            KitPill {
                PrometheeMark {
                    color: Promethee.running ? Style.accent : Style.muted
                }
                KitLabel {
                    font.weight: Font.Medium
                    color: Promethee.running ? Style.text : Style.muted
                    text: root.stateLabel
                }
            }

            KitScene {
                module: "promethee"
                vitals: Promethee.vitals
            }

            ColumnLayout {
                Layout.fillWidth: true
                visible: Promethee.available
                spacing: 3

                KitHero {
                    Layout.fillWidth: true
                    reading: root.reading
                }

                RowLayout {
                    spacing: 6

                    KitIcon {
                        iconSize: 13
                        color: Style.accent
                        name: "schedule"
                    }
                    KitLabel {
                        font.pixelSize: 12
                        color: Style.accent
                        text: root.since
                    }
                    Rectangle {
                        visible: root.context !== ""
                        implicitWidth: 3
                        implicitHeight: 3
                        radius: Style.pixelated ? 0 : 1.5
                        color: Style.faint
                    }
                    KitLabel {
                        font.pixelSize: 12
                        color: Style.muted
                        text: root.context
                    }
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                visible: Promethee.profile !== null
                spacing: 6

                KitLabel {
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                    font.letterSpacing: 0.6
                    color: Style.accent
                    text: Translation.tr("LEVEL %1").arg(Promethee.level.level)
                }
                GaugeBar {
                    Layout.fillWidth: true
                    ratio: Promethee.level.ratio
                    fillColor: Style.accent
                }
                RowLayout {
                    Layout.fillWidth: true

                    KitLabel {
                        Layout.fillWidth: true
                        font.pixelSize: 11
                        color: Style.faint
                        text: `${Promethee.grouped(Promethee.level.into)} / ${Promethee.grouped(Promethee.level.span)} XP`
                    }
                    KitLabel {
                        font.pixelSize: 11
                        color: Style.faint
                        text: Translation.tr("~%1 MIN").arg(Promethee.level.minutesLeft)
                    }
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                visible: Promethee.available
                spacing: 9

                Repeater {
                    model: root.facts
                    delegate: KitFact {
                        required property var modelData
                        Layout.fillWidth: true
                        icon: modelData.icon
                        label: modelData.label
                        value: modelData.value
                    }
                }
            }

            PrometheeApps {
                Layout.fillWidth: true
                visible: root.topApps.length > 0
                apps: root.topApps
            }

            KitLabel {
                Layout.fillWidth: true
                visible: root.notice !== ""
                wrapMode: Text.WordWrap
                font.pixelSize: 12
                color: Promethee.available && !Promethee.authenticated ? Style.alert : Style.muted
                text: root.notice
            }
        }

        KitFooter {
            Layout.fillWidth: true
            hint: root.hint
            aside: Promethee.available ? Translation.tr("Dashboard →") : ""
        }
    }
}
