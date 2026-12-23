import QtQuick
import Quickshell
import qs
import qs.services
import qs.modules.common
import qs.modules.common.functions
import qs.modules.common.widgets
import qs.modules.kit.core

Item {
    id: root
    readonly property string searchingText: LauncherSearch.query
    readonly property bool searching: searchingText !== ""
    readonly property var prefixes: Config.options.search.prefix
    readonly property int margin: Appearance.sizes.elevationMargin
    readonly property int limit: 15

    implicitWidth: panel.width + margin * 2
    implicitHeight: panel.height + margin * 2 + 8

    function focusFirstItem() {
        results.currentIndex = 0;
    }

    function focusSearchInput() {
        line.input.forceActiveFocus();
    }

    function disableExpandAnimation() {
    }

    function cancelSearch() {
        line.input.selectAll();
        LauncherSearch.query = "";
    }

    function setSearchingText(text) {
        line.input.text = text;
        LauncherSearch.query = text;
    }

    function complete(text) {
        LauncherSearch.query = text;
        line.input.text = text;
        focusSearchInput();
    }

    function eraseBackwards(wholeWord) {
        const input = line.input;
        const before = input.text.slice(0, input.cursorPosition);
        const kept = wholeWord ? before.replace(/\s*\S+\s*$/, "") : before.slice(0, -1);
        input.text = kept + input.text.slice(input.cursorPosition);
        input.cursorPosition = input.text.length;
    }

    function type(text) {
        const input = line.input;
        const place = input.cursorPosition;
        input.text = input.text.slice(0, place) + text + input.text.slice(place);
        input.cursorPosition = place + text.length;
        focusFirstItem();
    }

    Keys.onPressed: event => {
        if (event.key === Qt.Key_Escape || line.input.activeFocus)
            return;
        const printable = event.text?.length === 1 && event.text.charCodeAt(0) >= 0x20;
        const reserved = [Qt.Key_Enter, Qt.Key_Return, Qt.Key_Delete].includes(event.key);
        if (event.key !== Qt.Key_Backspace && (!printable || reserved))
            return;
        focusSearchInput();
        if (event.key === Qt.Key_Backspace)
            eraseBackwards((event.modifiers & Qt.ControlModifier) !== 0);
        else
            type(event.text);
        event.accepted = true;
    }

    component Slate: Item {
        required property real from
        required property real to
        y: from
        width: panel.width
        height: to - from

        Bezel {
            anchors.fill: parent
        }
    }

    Item {
        id: panel
        readonly property int depth: line.form === "islands" ? 8 : 10
        readonly property bool parted: line.form === "islands"
        readonly property real seam: parted ? 44 + depth * 2 : 0
        x: root.margin
        y: root.margin
        width: line.implicitWidth + depth * 2
        height: strip.reach + depth + (root.searching ? results.height + footer.height + 18 : 0)

        Behavior on height {
            enabled: GlobalStates.overviewOpen && root.searching
            NumberAnimation {
                duration: 180
                easing.type: Easing.OutCubic
            }
        }

        Slate {
            from: 0
            to: panel.parted ? panel.seam : panel.height
        }
        Slate {
            visible: panel.parted
            from: panel.seam + 6
            to: panel.height
        }

        SeekerLine {
            id: line
            x: panel.depth
            y: panel.depth
            width: panel.width - panel.depth * 2
            query: root.searchingText
            onReworded: text => root.complete(text)
            onConfirmed: results.itemAtIndex(0)?.run()
            onCompleted: {
                if (LauncherSearch.results.length > 0)
                    root.complete(LauncherSearch.results[0].name);
            }
        }

        Outlet {
            id: strip
            readonly property int reach: implicitHeight > 0 ? y + implicitHeight : line.y + line.height
            x: panel.depth
            y: line.y + line.height + 10
            width: line.width
            name: "overview"
            given: ({ query: root.searchingText })
        }

        Item {
            x: panel.depth
            y: strip.reach + 10
            width: line.width
            height: panel.height - y - panel.depth
            clip: true
            visible: root.searching

            ListView {
                id: results
                width: parent.width
                height: Math.min(600, contentHeight)
                clip: true
                spacing: 4
                highlightMoveDuration: 100
                KeyNavigation.up: line.input

                onFocusChanged: {
                    if (focus)
                        currentIndex = Math.min(1, count - 1);
                }

                Connections {
                    target: root
                    function onSearchingTextChanged() {
                        if (results.count > 0)
                            results.currentIndex = 0;
                    }
                }
                Connections {
                    target: LauncherSearch
                    function onResultsChanged() {
                        const chosen = results.activeFocus ? results.currentIndex : 0;
                        found.values = LauncherSearch.results.slice(0, root.limit);
                        results.currentIndex = Math.min(chosen, results.count - 1);
                        everything.restart();
                    }
                }
                Timer {
                    id: everything
                    interval: 200
                    onTriggered: found.values = LauncherSearch.results ?? []
                }

                model: ScriptModel {
                    id: found
                    objectProp: "key"
                }
                delegate: SeekerResult {
                    required property var modelData
                    width: results.width
                    entry: modelData
                    query: StringUtils.cleanOnePrefix(root.searchingText, Object.values(root.prefixes).filter(prefix => typeof prefix === "string"))
                    onCompleted: text => root.complete(text)
                }
            }

            SeekerFooter {
                id: footer
                y: results.height + 8
                width: parent.width
                count: results.count
            }
        }
    }
}
