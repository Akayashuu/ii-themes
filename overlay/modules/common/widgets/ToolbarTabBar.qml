import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import qs.modules.kit.controls
import qs.modules.kit.outfit

Item {
    id: root
    required property var tabButtonList
    property alias currentIndex: turns.currentIndex

    Layout.alignment: Qt.AlignHCenter | Qt.AlignVCenter
    implicitWidth: bar.implicitWidth
    implicitHeight: bar.implicitHeight

    function incrementCurrentIndex() {
        turns.incrementCurrentIndex();
    }

    function decrementCurrentIndex() {
        turns.decrementCurrentIndex();
    }

    function setCurrentIndex(index) {
        turns.setCurrentIndex(index);
    }

    TabBar {
        id: turns
        visible: false
        background: null

        Repeater {
            model: root.tabButtonList.length
            delegate: TabButton {}
        }
    }

    Loader {
        id: bar
        anchors.fill: parent
        sourceComponent: Outfit.worn ? tabs : original
    }

    Component {
        id: tabs
        KitTabs {
            tabs: root.tabButtonList
            current: root.currentIndex
            onPicked: index => root.setCurrentIndex(index)
        }
    }
    Component {
        id: original
        UpstreamToolbarTabBar {
            tabButtonList: root.tabButtonList
            currentIndex: root.currentIndex
            onCurrentIndexChanged: root.setCurrentIndex(currentIndex)
        }
    }
}
