import QtQuick
import Quickshell
import qs.services
import qs.modules.common.widgets
import qs.modules.kit.core

Item {
    id: root
    readonly property var skin: Style.skin
    readonly property var tasks: {
        const numbered = Todo.list.map((task, index) => ({ index, content: task.content, done: task.done }));
        return [...numbered.filter(task => !task.done), ...numbered.filter(task => task.done)];
    }

    function handle(event) {
        if (event.key !== Qt.Key_N || field.activeFocus)
            return false;
        field.forceActiveFocus();
        return true;
    }

    function submit() {
        if (field.text.trim() === "")
            return;
        Todo.addTask(field.text.trim());
        field.text = "";
    }

    Slab {
        width: parent.width - add.width - 6
        height: 28
        raised: false
        color: Qt.tint(Style.barGround, Qt.alpha(root.skin.ink, field.activeFocus ? 0.2 : 0.1))

        StyledTextInput {
            id: field
            anchors.fill: parent
            anchors.leftMargin: 10
            anchors.rightMargin: 10
            verticalAlignment: TextInput.AlignVCenter
            clip: true
            font.family: Style.family
            font.pixelSize: 13
            color: root.skin.ink
            onAccepted: root.submit()
            Keys.onEscapePressed: event => {
                text = "";
                focus = false;
                event.accepted = true;
            }

            KitLabel {
                anchors.verticalCenter: parent.verticalCenter
                visible: field.text === ""
                color: root.skin.dim
                text: "Nouvelle tâche"
            }
        }
    }
    SideButton {
        id: add
        anchors.right: parent.right
        implicitHeight: 28
        icon: "add"
        enabled: field.text.trim() !== ""
        lit: enabled
        onClicked: root.submit()
    }

    KitLabel {
        anchors.centerIn: list
        visible: root.tasks.length === 0
        color: root.skin.dim
        text: "Rien à faire"
    }

    StyledListView {
        id: list
        y: 36
        width: parent.width
        height: parent.height - y
        clip: true
        spacing: 3
        popin: false
        animateAppearance: false
        model: root.tasks
        delegate: MouseArea {
            id: row
            required property var modelData
            readonly property bool done: modelData.done
            width: ListView.view?.width ?? 0
            height: Math.max(26, content.implicitHeight + 8)
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: done ? Todo.markUnfinished(modelData.index) : Todo.markDone(modelData.index)

            Rectangle {
                anchors.fill: parent
                color: Qt.alpha(root.skin.ink, row.containsMouse ? 0.1 : 0)
            }
            Rectangle {
                x: 6
                anchors.verticalCenter: parent.verticalCenter
                width: 14
                height: 14
                color: "transparent"
                border.width: 2
                border.color: row.done ? root.skin.dim : root.skin.glow

                Rectangle {
                    anchors.centerIn: parent
                    visible: row.done
                    width: 6
                    height: 6
                    color: root.skin.dim
                }
            }
            KitLabel {
                id: content
                anchors.verticalCenter: parent.verticalCenter
                x: 30
                width: parent.width - x - 34
                wrapMode: Text.Wrap
                font.strikeout: row.done
                color: row.done ? root.skin.dim : root.skin.ink
                text: row.modelData.content
            }
            SideButton {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                implicitHeight: 24
                quiet: true
                visible: row.containsMouse || containsMouse
                icon: "close"
                hint: "Supprimer"
                onClicked: Todo.deleteItem(row.modelData.index)
            }
        }
    }
}
