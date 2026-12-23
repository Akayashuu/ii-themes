import QtQuick
import qs.modules.kit.core

KitLabel {
    required property string query
    readonly property bool answer: true
    visible: query !== ""
    height: implicitHeight
    text: `= ${query}`
}
