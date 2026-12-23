import QtQuick
import qs.modules.common
import qs.modules.ii.overlay
import qs.modules.kit.controls
import qs.modules.kit.core
import qs.modules.kit.dock
import qs.services

Item {
    id: root
    readonly property string form: Style.panelForm
    readonly property real screen: form === "capsule" ? 96 : 0
    readonly property real prow: screen > 0 ? screen + 18 : 0
    readonly property real wake: form === "horizon" ? 110 : 0
    readonly property var opened: Persistent.states.overlay.open

    implicitWidth: groups.implicitWidth + groups.padding * 2 + prow + wake * 2
    implicitHeight: 60

    function toggle(identifier) {
        Persistent.states.overlay.open = opened.includes(identifier) ? opened.filter(name => name !== identifier) : [...opened, identifier];
    }

    DockGround {
        anchors.fill: parent
        inset: root.wake
        screen: root.screen
        berths: [widgets, clock, ...(Battery.available ? [charge] : [])].map(item => {
            const from = groups.x + item.x;
            return { from: from - groups.padding, to: from + item.width + groups.padding };
        })
    }

    Row {
        id: groups
        readonly property real padding: 12
        x: root.wake + padding + root.prow
        height: parent.height
        spacing: root.form === "islands" ? padding * 2 + 6 : padding * 2

        Row {
            id: widgets
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4

            Repeater {
                model: OverlayContext.availableWidgets
                delegate: KitButton {
                    required property var modelData
                    width: 40
                    height: 40
                    quiet: true
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    icon: modelData.materialSymbol
                    hint: WidgetNames.known[modelData.identifier] ?? ""
                    lit: root.opened.includes(modelData.identifier)
                    onClicked: event => {
                        if (event.button === Qt.RightButton)
                            OverlayContext.requestCenter(modelData.identifier);
                        else
                            root.toggle(modelData.identifier);
                    }
                }
            }
        }
        Item {
            id: clock
            anchors.verticalCenter: parent.verticalCenter
            width: Style.pixelated ? pixels.width : digits.width
            height: Style.pixelated ? pixels.height : digits.height

            PixelText {
                id: pixels
                visible: Style.pixelated
                pixelSize: 3
                color: Style.skin.ink
                text: DateTime.time
            }
            KitLabel {
                id: digits
                visible: !Style.pixelated
                font.pixelSize: 24
                font.weight: Font.DemiBold
                color: Style.skin.ink
                text: DateTime.time
            }
        }
        Row {
            id: charge
            anchors.verticalCenter: parent.verticalCenter
            visible: Battery.available
            spacing: 6

            KitIcon {
                anchors.verticalCenter: parent.verticalCenter
                name: Battery.isCharging ? "battery_charging_full" : "battery_full"
                iconSize: 20
                color: Battery.isLowAndNotCharging ? Style.skin.alarm : Style.skin.glow
            }
            KitLabel {
                anchors.verticalCenter: parent.verticalCenter
                font.pixelSize: 15
                font.weight: Font.Bold
                color: Style.skin.ink
                text: Lang.percent(Math.round(Battery.percentage * 100))
            }
        }
    }
}
