import QtQuick
import qs.services
import qs.modules.kit.core
import qs.modules.kit.overview

Item {
    id: root
    property string searchingText: LauncherSearch.query

    implicitWidth: shown.implicitWidth
    implicitHeight: shown.implicitHeight

    function focusFirstItem() {
        shown.item.focusFirstItem();
    }

    function focusSearchInput() {
        shown.item.focusSearchInput();
    }

    function disableExpandAnimation() {
        shown.item.disableExpandAnimation();
    }

    function cancelSearch() {
        shown.item.cancelSearch();
    }

    function setSearchingText(text) {
        shown.item.setSearchingText(text);
    }

    Loader {
        id: shown
        focus: true
        sourceComponent: Settings.values.overview !== "ii" ? themed : original
    }

    Component {
        id: themed
        Seeker {}
    }

    Component {
        id: original
        UpstreamSearchWidget {}
    }
}
