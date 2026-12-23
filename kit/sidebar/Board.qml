import QtQuick
import qs.modules.common
import qs.modules.kit.clock
import qs.modules.kit.controls
import qs.modules.kit.core

Plate {
    id: root
    readonly property var memory: Persistent.states.sidebar.bottomGroup
    readonly property bool collapsed: memory.collapsed
    readonly property int tab: Math.max(0, Math.min(tabs.length - 1, memory.tab))
    readonly property var tabs: [
        { icon: "calendar_month", name: Lang.tr("Calendar"), page: calendar },
        { icon: "done_outline", name: Lang.tr("To do"), page: tasks },
        { icon: "schedule", name: Lang.tr("Timer"), page: timer },
        ...Plugs.into("sidebar.right").map(module => ({ icon: Modules.iconOf(module), name: Modules.titleOf(module), page: extension, module }))
    ]
    readonly property bool crowded: tabs.length > (width < 400 ? 3 : 4)

    clip: true

    function handle(event) {
        const paging = event.key === Qt.Key_PageDown || event.key === Qt.Key_PageUp;
        if (paging && event.modifiers === Qt.ControlModifier) {
            memory.tab = Math.max(0, Math.min(tabs.length - 1, tab + (event.key === Qt.Key_PageDown ? 1 : -1)));
            return true;
        }
        if (collapsed || event.modifiers !== Qt.NoModifier && !paging)
            return false;
        return page.item?.handle(event) ?? false;
    }

    Item {
        width: parent.width
        height: 28

        Row {
            visible: !root.collapsed
            spacing: 6

            Repeater {
                model: root.tabs
                delegate: KitButton {
                    required property var modelData
                    required property int index
                    implicitHeight: 28
                    icon: modelData.icon
                    text: root.crowded && !lit ? "" : modelData.name
                    hint: root.crowded ? modelData.name : ""
                    lit: index === root.tab
                    onClicked: root.memory.tab = index
                }
            }
        }
        KitLabel {
            visible: root.collapsed
            anchors.verticalCenter: parent.verticalCenter
            font.weight: Font.Bold
            color: root.skin.ink
            text: `${Clock.weekday} ${Clock.dayMonth} · ${Lang.many(Clock.tasks.length, "%1 task", "%1 tasks")}`
        }
        KitButton {
            anchors.right: parent.right
            implicitHeight: 28
            icon: root.collapsed ? "keyboard_arrow_up" : "keyboard_arrow_down"
            hint: root.collapsed ? Lang.tr("Expand") : Lang.tr("Collapse")
            onClicked: root.memory.collapsed = !root.collapsed
        }
    }

    Loader {
        id: page
        visible: active
        active: !root.collapsed
        width: parent.width
        height: 180
        sourceComponent: root.tabs[root.tab].page
    }

    Component {
        id: calendar
        BoardCalendar {}
    }
    Component {
        id: tasks
        BoardTasks {}
    }
    Component {
        id: timer
        BoardTimer {}
    }
    Component {
        id: extension
        Plug {
            module: root.tabs[root.tab].module ?? ""
            outlet: "sidebar.right"

            function handle(event) {
                return item?.handle?.(event) ?? false;
            }
        }
    }
}
