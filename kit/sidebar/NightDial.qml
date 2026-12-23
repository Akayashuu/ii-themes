import QtQuick
import qs.services
import qs.modules.kit.controls
import qs.modules.kit.core

Item {
    id: root
    required property string from
    required property string to
    required property real warmth
    property bool lit: false
    property int minute: DateTime.clock.hours * 60 + DateTime.clock.minutes
    readonly property var skin: Style.skin
    readonly property int start: read(from)
    readonly property int end: read(to)
    readonly property color amber: Tones.blend("#ffd9a0", "#ff7a2e", warmth)
    readonly property int grain: Style.pixelated ? 4 : 2
    readonly property int horizon: 92

    signal rescheduled(string from, string to)

    implicitHeight: 132

    function read(clock) {
        const [hours, minutes] = clock.split(":").map(Number);
        return hours * 60 + minutes;
    }

    function write(minute) {
        const rounded = (Math.round(minute / 15) * 15 + 1440) % 1440;
        return `${String(Math.floor(rounded / 60)).padStart(2, "0")}:${String(rounded % 60).padStart(2, "0")}`;
    }

    function placeOf(minute) {
        return (minute + 720) % 1440 / 1440 * width;
    }

    function minuteAt(position) {
        return (Math.max(0, Math.min(0.9999, position / width)) * 1440 + 720) % 1440;
    }

    function isNight(minute) {
        return start < end ? minute >= start && minute < end : minute >= start || minute < end;
    }

    function heightAt(minute) {
        return horizon - 14 - Math.abs(Math.cos(minute / 1440 * 2 * Math.PI)) * 52;
    }

    Canvas {
        readonly property var look: [root.start, root.end, root.amber, root.skin.ink, root.skin.glow, width, height, root.lit, root.grain]
        anchors.fill: parent
        antialiasing: false
        onLookChanged: requestPaint()
        onPaint: {
            const context = getContext("2d");
            context.reset();
            const grain = root.grain;
            for (let x = 0; x < width; x += grain) {
                const minute = root.minuteAt(x);
                const night = root.isNight(minute);
                context.fillStyle = night ? Qt.alpha(root.amber, root.lit ? 0.34 : 0.2) : Qt.alpha(root.skin.ink, 0.07);
                context.fillRect(x, 0, grain, root.horizon);
                if (x / grain % 3 === 0) {
                    context.fillStyle = night ? root.amber : Qt.alpha(root.skin.ink, 0.4);
                    context.fillRect(x, Math.round(root.heightAt(minute) / grain) * grain, grain, grain);
                }
            }
            context.fillStyle = Qt.alpha(root.skin.ink, 0.5);
            context.fillRect(0, root.horizon, width, 2);
            for (let hour = 0; hour < 24; hour += 2)
                context.fillRect(Math.round(root.placeOf(hour * 60)), root.horizon + 2, 2, hour % 6 === 0 ? 8 : 4);
        }
    }

    Repeater {
        model: [18, 0, 6]
        delegate: KitLabel {
            required property int modelData
            x: root.placeOf(modelData * 60) - width / 2
            y: root.horizon + 14
            font.pixelSize: 11
            color: root.skin.dim
            text: Lang.tr("%1 h", modelData)
        }
    }

    KitIcon {
        readonly property bool night: root.isNight(root.minute)
        x: Math.max(0, Math.min(root.width - width, root.placeOf(root.minute) - width / 2))
        y: root.heightAt(root.minute) - height / 2
        name: night ? "bedtime" : "wb_sunny"
        grain: 3
        iconSize: 26
        color: night ? root.amber : root.skin.glow
    }

    Repeater {
        model: [true, false]
        delegate: MouseArea {
            id: handle
            required property bool modelData
            readonly property int minute: modelData ? root.start : root.end
            x: Math.max(0, Math.min(root.width - width, root.placeOf(minute) - width / 2))
            y: 0
            width: 46
            height: root.horizon + 6
            hoverEnabled: true
            preventStealing: true
            cursorShape: Qt.SizeHorCursor
            onPositionChanged: event => {
                if (!pressed)
                    return;
                const wished = root.write(root.minuteAt(mapToItem(root, event.x, 0).x));
                if (wished !== (modelData ? root.to : root.from))
                    root.rescheduled(modelData ? wished : root.from, modelData ? root.to : wished);
            }

            Rectangle {
                x: root.placeOf(handle.minute) - handle.x - 1
                width: 3
                height: root.horizon
                color: root.amber
            }
            Slab {
                y: root.horizon - 20
                width: parent.width
                height: 24
                pressed: handle.pressed
                color: handle.containsMouse ? Qt.lighter(root.amber, 1.1) : root.amber

                KitLabel {
                    anchors.centerIn: parent
                    font.pixelSize: 12
                    font.weight: Font.Bold
                    color: "#2a1608"
                    text: handle.modelData ? root.from : root.to
                }
            }
        }
    }
}
