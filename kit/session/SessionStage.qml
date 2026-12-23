import QtQuick
import qs.modules.kit.core

MouseArea {
    id: root
    readonly property int grain: Math.max(4, Math.round(height / 150))
    readonly property var vitals: ({
        awake: !departure.leaving,
        asleep: departure.leaving,
        level: departure.leaving ? 0 : 0.35 + 0.65 * departure.chosen / departure.choices.length,
        agitation: departure.leaving ? 1 : 0.3,
        stormy: departure.warnings.length > 0
    })

    signal closed()

    focus: true
    onClicked: departure.cancel()
    Keys.onPressed: event => {
        const steps = {
            [Qt.Key_Left]: -1,
            [Qt.Key_Right]: 1,
            [Qt.Key_Up]: -departure.breadth,
            [Qt.Key_Down]: departure.breadth,
            [Qt.Key_Backtab]: -1,
            [Qt.Key_Tab]: 1
        }[event.key];
        if (steps !== undefined)
            departure.steer(steps);
        else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter)
            departure.leave(departure.chosen);
        else if (event.key === Qt.Key_Escape)
            departure.cancel();
        else
            return;
        event.accepted = true;
    }

    Departure {
        id: departure
        onClosed: root.closed()
    }

    Rectangle {
        anchors.fill: parent
        color: Style.card
    }

    Slot {
        anchors.fill: parent
        name: "session.stage"
        given: ({ departure, vitals: root.vitals })
        fallback: Component {
            SessionParade {}
        }
    }

    PixelText {
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.round(root.height * 0.06)
        pixelSize: Math.round(root.grain / 2)
        color: Style.skin.skyDim
        shade: Style.skin.skyShade
        text: Style.skin.word("session", Lang.tr("Session"))
    }

    Plate {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Math.round(root.height * 0.05)
        width: Math.min(root.width - 40, Math.max(420, caption.implicitWidth + skin.padding * 2, ...departure.warnings.map(warning => warning.length * 9)))
        hot: departure.warnings.length > 0

        PixelText {
            id: caption
            anchors.horizontalCenter: parent.horizontalCenter
            pixelSize: Math.round(root.grain * 0.6)
            color: Style.skin.ink
            text: departure.choice.title
        }
        KitLabel {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            font.pixelSize: 14
            color: Style.skin.dim
            text: departure.leaving ? Lang.tr("Esc to stay") : Lang.tr("Arrows to choose, Enter to confirm, Esc to stay")
        }
        Repeater {
            model: departure.warnings
            delegate: KitLabel {
                required property string modelData
                width: parent?.width ?? 0
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.Wrap
                font.pixelSize: 14
                color: Style.alert
                text: modelData
            }
        }
    }
}
