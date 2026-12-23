import QtQuick
import qs.modules.kit.controls
import qs.modules.kit.core

Slab {
    id: root
    required property var context
    required property bool controlled
    readonly property int step: 15
    readonly property int room: Math.max(0, Math.floor((width - 52) / step))
    readonly property bool gripped: input.selectedText !== ""

    implicitHeight: 46
    raised: false
    color: Qt.tint(Style.barGround, Qt.alpha(Style.skin.ink, input.activeFocus ? 0.18 : 0.1))

    function take() {
        input.forceActiveFocus();
    }

    KitIcon {
        id: mark
        x: 14
        anchors.verticalCenter: parent.verticalCenter
        name: root.context.fingerprintsConfigured ? "fingerprint" : "lock"
        iconSize: 20
        lively: false
        color: Style.skin.glow
    }

    TextInput {
        id: input
        anchors.fill: parent
        anchors.leftMargin: 42
        focus: true
        enabled: !root.context.unlockInProgress
        echoMode: TextInput.Password
        inputMethodHints: Qt.ImhSensitiveData
        color: "transparent"
        selectionColor: "transparent"
        selectedTextColor: "transparent"
        clip: true
        cursorDelegate: Item {}
        onTextChanged: root.context.currentText = text
        onAccepted: root.context.tryUnlock(root.controlled)
        Keys.onPressed: root.context.resetClearTimer()

        Connections {
            target: root.context
            function onCurrentTextChanged() {
                input.text = root.context.currentText;
            }
        }
    }

    KitLabel {
        x: 42
        anchors.verticalCenter: parent.verticalCenter
        visible: input.text === ""
        font.pixelSize: 14
        color: Style.skin.dim
        text: Lang.tr("Enter password")
    }

    Row {
        x: 42
        anchors.verticalCenter: parent.verticalCenter
        spacing: 5

        Repeater {
            model: Math.min(root.room, input.text.length)
            delegate: Rectangle {
                width: root.step - 5
                height: width
                radius: Style.pixelated ? 0 : width / 2
                color: root.gripped ? Style.skin.ink : Style.skin.glow

                NumberAnimation on scale {
                    from: 1.9
                    to: 1
                    duration: 160
                    easing.type: Easing.OutCubic
                }
            }
        }
    }
}
