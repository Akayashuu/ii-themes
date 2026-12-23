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

    Surface {
        id: shown
        focus: true
        dressed: Settings.values.overview !== "ii"
        themed: Component {
            Seeker {}
        }
        original: Component {
            UpstreamSearchWidget {}
        }
    }
}
