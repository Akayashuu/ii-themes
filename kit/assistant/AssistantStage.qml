import QtQuick
import QtQuick.Controls
import qs.modules.common
import qs.modules.ii.sidebarLeft
import qs.modules.kit.controls
import qs.modules.kit.core

Hall {
    id: root
    required property var scopeRoot
    readonly property bool animated: Config.options.policies.weeb !== 0
    readonly property bool closeted: Config.options.policies.weeb === 2
    readonly property var chapters: [
        { icon: "neurology", name: Lang.tr("Intelligence"), told: Config.options.policies.ai !== 0, page: chat },
        { icon: "translate", name: Lang.tr("Translator"), told: Config.options.sidebar.translator.enable, page: translator },
        { icon: "bookmark_heart", name: Lang.tr("Anime"), told: animated && !closeted, page: anime }
    ].filter(chapter => chapter.told)

    radius: Appearance.rounding.screenRounding - Appearance.sizes.hyprlandGapsOut + 1
    visible: Conversation.open
    vitals: Conversation.vitals
    title: Style.skin.word("assistant", Lang.tr("Assistant"))
    status: Conversation.interlocutor

    function focusActiveItem() {
        swipeView.currentItem?.item?.forceActiveFocus();
    }

    function turn(places) {
        swipeView.setCurrentIndex(Math.max(0, Math.min(swipeView.count - 1, swipeView.currentIndex + places)));
    }

    Slot {
        width: parent.width
        height: root.skyline
        name: "assistant.signal"
        given: ({ vitals: root.vitals, ground: root.surfaceAt(root.width / 2) })
        fallback: Component {
            Murmur {}
        }
    }

    FocusScope {
        id: desk
        x: 12
        y: root.skyline
        width: parent.width - 24
        height: parent.height - y - 12
        focus: true
        Keys.onPressed: event => {
            const places = { [Qt.Key_PageDown]: 1, [Qt.Key_PageUp]: -1 }[event.key];
            if (event.modifiers !== Qt.ControlModifier || !places)
                return;
            root.turn(places);
            event.accepted = true;
        }

        Rectangle {
            anchors.fill: parent
            radius: Style.skin.radius
            color: Style.barGround
            border.width: Math.max(1, Style.skin.border)
            border.color: Style.skin.edge
        }

        KitTabs {
            id: tabs
            anchors.horizontalCenter: parent.horizontalCenter
            y: 10
            visible: root.chapters.length > 1
            tabs: root.chapters
            current: swipeView.currentIndex
            onPicked: index => swipeView.setCurrentIndex(index)
        }

        SwipeView {
            id: swipeView
            anchors.fill: parent
            anchors.margins: 6
            anchors.topMargin: tabs.visible ? tabs.y + tabs.height + 6 : 6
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
            anchors.centerIn: parent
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
