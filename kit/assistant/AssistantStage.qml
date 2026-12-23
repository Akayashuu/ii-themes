import QtQuick
import QtQuick.Controls
import qs.modules.common
import qs.modules.ii.sidebarLeft
import qs.modules.kit.controls
import qs.modules.kit.core
import qs.modules.kit.sidebar

Wing {
    id: root
    required property var scopeRoot
    readonly property bool animated: Config.options.policies.weeb !== 0
    readonly property bool closeted: Config.options.policies.weeb === 2
    readonly property var chapters: [
        { icon: "neurology", name: Lang.tr("Intelligence"), told: Config.options.policies.ai !== 0, page: chat },
        { icon: "translate", name: Lang.tr("Translator"), told: Config.options.sidebar.translator.enable, page: translator },
        { icon: "bookmark_heart", name: Lang.tr("Anime"), told: animated && !closeted, page: anime }
    ].filter(chapter => chapter.told)

    readonly property var plate: placePlate(plan.desk, plan.gap, tabs.visible ? tabs.height : 0)

    leftward: true
    visible: Conversation.open
    vitals: Conversation.vitals
    porthole: {
        const { x, y, width, height } = plan.desk;
        const depth = Math.min(plan.skyline, Math.round(height * 0.24));
        return Qt.rect(x, y + height - depth, width, depth);
    }

    function placePlate(desk, gap, shelf) {
        const apart = shelf > 0 ? shelf + gap : 0;
        if (plan.form === "islands")
            return Qt.rect(desk.x, desk.y + apart, desk.width, desk.height - apart);
        if (plan.form === "capsule")
            return Qt.rect(desk.x, desk.y, desk.width, desk.height - porthole.height - gap - apart);
        return desk;
    }

    function focusActiveItem() {
        swipeView.currentItem?.item?.forceActiveFocus();
    }

    function turn(places) {
        swipeView.setCurrentIndex(Math.max(0, Math.min(swipeView.count - 1, swipeView.currentIndex + places)));
    }

    Slot {
        x: root.view.x
        y: root.view.y
        width: root.view.width
        height: root.view.height
        visible: height >= 120
        name: "assistant.signal"
        given: ({ vitals: root.vitals, ground: root.surfaceAt(root.width / 2) })
        fallback: Component {
            Murmur {}
        }
    }

    WingHeading {
        plan: root.plan
        status: Conversation.interlocutor
        title: Style.skin.word("assistant", Lang.tr("Assistant"))
    }

    FocusScope {
        id: desk
        anchors.fill: parent
        focus: true
        Keys.onPressed: event => {
            const places = { [Qt.Key_PageDown]: 1, [Qt.Key_PageUp]: -1 }[event.key];
            if (event.modifiers !== Qt.ControlModifier || !places)
                return;
            root.turn(places);
            event.accepted = true;
        }

        Rectangle {
            x: root.plate.x
            y: root.plate.y
            width: root.plate.width
            height: root.plate.height
            visible: !root.plan.railed
            radius: Style.skin.radius
            color: Style.barGround
            border.width: Math.max(1, Style.skin.border)
            border.color: Style.skin.edge
        }

        KitTabs {
            id: tabs
            readonly property bool inlaid: root.plan.form === "horizon"
            x: root.plan.railed ? (root.plan.rail - width) / 2 : (parent.width - width) / 2
            y: ({ islands: root.plan.desk.y, capsule: root.plate.y + root.plate.height + root.plan.gap, strip: 14 })[root.plan.form] ?? root.plate.y + 10
            visible: root.chapters.length > 1
            vertical: root.plan.railed
            tabs: root.chapters
            current: swipeView.currentIndex
            onPicked: index => swipeView.setCurrentIndex(index)
        }

        SwipeView {
            id: swipeView
            readonly property int margin: root.plan.railed ? 0 : 6
            readonly property real shelf: tabs.visible && tabs.inlaid ? tabs.height + 10 : 0
            x: root.plate.x + margin
            y: root.plate.y + margin + shelf
            width: root.plate.width - margin * 2
            height: root.plate.height - margin * 2 - shelf
            clip: true
            focus: true

            Repeater {
                model: root.chapters
                delegate: Loader {
                    required property var modelData
                    sourceComponent: modelData.page
                }
            }
        }

        KitLabel {
            x: root.plate.x + (root.plate.width - width) / 2
            y: root.plate.y + (root.plate.height - height) / 2
            visible: root.chapters.length === 0
            color: Style.skin.dim
            text: Lang.tr("Nothing")
        }
    }

    Component {
        id: chat
        AiChat {}
    }
    Component {
        id: translator
        Translator {}
    }
    Component {
        id: anime
        Anime {}
    }
}
