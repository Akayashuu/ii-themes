import QtQuick
import qs.modules.common.widgets
import qs.modules.kit.core

Slab {
    id: root
    property alias text: input.text
    property alias secret: input.masked
    property string label: ""
    readonly property bool typing: input.activeFocus

    signal submitted()
    signal abandoned()

    implicitHeight: Style.roomy ? Style.controlHeight : 28
    raised: false
    color: Qt.tint(Style.footing, Qt.alpha(Style.skin.ink, typing ? 0.2 : 0.1))

    function take() {
        input.forceActiveFocus();
    }

    StyledTextInput {
        id: input
        property bool masked: false
        anchors.fill: parent
        anchors.leftMargin: 10
        anchors.rightMargin: 10
        verticalAlignment: TextInput.AlignVCenter
        clip: true
        echoMode: masked ? TextInput.Password : TextInput.Normal
        inputMethodHints: masked ? Qt.ImhSensitiveData : Qt.ImhNone
        font.family: Style.family
        font.pixelSize: Style.bodySize
        color: Style.skin.ink
        onAccepted: root.submitted()
        Keys.onEscapePressed: event => {
            text = "";
            focus = false;
            event.accepted = true;
            root.abandoned();
        }

        KitLabel {
            anchors.verticalCenter: parent.verticalCenter
            visible: input.text === ""
            color: Style.noteInk
            text: root.label
        }
    }
}
