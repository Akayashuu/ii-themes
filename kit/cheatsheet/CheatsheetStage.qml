import QtQuick
import qs.modules.common
import qs.modules.kit.controls
import qs.modules.kit.core

FocusScope {
    id: root
    property string group: ""
    readonly property bool chemical: Persistent.states.cheatsheet.tabIndex === 1
    readonly property var shortcuts: Shortcuts.found(search.text, group)

    signal closed()

    focus: true
    Component.onCompleted: search.take()
    Keys.onPressed: event => {
        const steps = {
            [Qt.Key_Left]: -1,
            [Qt.Key_Right]: 1,
            [Qt.Key_Up]: -wall.columns,
            [Qt.Key_Down]: wall.columns
        }[event.key];
        const turning = event.modifiers & Qt.ControlModifier && [Qt.Key_PageDown, Qt.Key_PageUp, Qt.Key_Tab, Qt.Key_Backtab].includes(event.key);
        if (turning)
            show(chemical ? 0 : 1);
        else if (event.key === Qt.Key_Escape)
            closed();
        else if (steps !== undefined && !chemical)
            wall.step(steps);
        else
            return;
        event.accepted = true;
    }

    function show(tab) {
        Persistent.states.cheatsheet.tabIndex = tab;
    }

    function open(group) {
        root.group = group;
        show(0);
    }

    Cabin {
        anchors.fill: parent
        title: Style.skin.word("cheatsheet", Lang.tr("Shortcuts"))
        status: Lang.many(root.shortcuts.length, "%1 shortcut", "%1 shortcuts")
        vitals: ({
            awake: true,
            asleep: false,
            level: Shortcuts.all.length ? root.shortcuts.length / Shortcuts.all.length : 0,
            agitation: 0.3,
            stormy: false
        })

        desk: [
            Plate {
                width: parent?.width ?? 0
                place: 1

                KitField {
                    id: search
                    width: parent.width
                    height: Style.controlHeight
                    label: Lang.tr("Search a shortcut")
                    onTextChanged: root.show(0)
                    onAbandoned: root.closed()
                }
            },
            Plate {
                width: parent?.width ?? 0
                place: 2

                KitEntry {
                    width: parent.width
                    icon: "keyboard"
                    text: Lang.tr("All")
                    aside: Shortcuts.all.length
                    lit: !root.chemical && root.group === ""
                    onClicked: root.open("")
                }
                Repeater {
                    model: Shortcuts.groups
                    delegate: KitEntry {
                        required property var modelData
                        width: parent?.width ?? 0
                        icon: "chevron_right"
                        text: modelData.name
                        aside: modelData.count
                        lit: !root.chemical && root.group === modelData.name
                        onClicked: root.open(modelData.name)
                    }
                }
            },
            Plate {
                width: parent?.width ?? 0
                place: 3

                KitEntry {
                    width: parent.width
                    icon: "experiment"
                    text: Lang.tr("Elements")
                    lit: root.chemical
                    onClicked: root.show(1)
                }
            }
        ]

        ShortcutWall {
            id: wall
            visible: !root.chemical
            width: parent.width
            height: map.y - 12
            shortcuts: root.shortcuts
        }
        Slot {
            id: map
            visible: !root.chemical
            y: parent.height - height
            width: parent.width
            height: Math.min(Math.round(parent.height * 0.38), Math.round(width / KeyPlan.span.width * KeyPlan.span.height))
            name: "cheatsheet.map"
            given: ({ keys: KeyPlan.keys, span: KeyPlan.span, lit: wall.chosen?.lit ?? [], known: Shortcuts.known })
            fallback: Component {
                KeyboardMap {}
            }
        }
        Loader {
            anchors.fill: parent
            active: root.chemical
            sourceComponent: ElementWall {}
        }
        KitButton {
            anchors.right: parent.right
            visible: root.chemical
            icon: "close"
            hint: Lang.tr("Close")
            onClicked: root.closed()
        }
    }
}
