import QtQuick
import qs.modules.kit.core

QtObject {
    id: root
    required property real width
    required property real height
    property bool leftward: false
    readonly property string form: Style.panelForm
    readonly property bool railed: form === "strip"
    readonly property bool terse: railed || form === "capsule"
    readonly property int gap: Math.max(8, Style.skin.gap)
    readonly property int skyline: Style.panoramic ? Style.skin.clearing : 142
    readonly property int rail: railed ? 50 : 0
    readonly property int crown: railed ? 60 : form === "capsule" ? 64 : skyline
    readonly property int margin: ({ islands: 0, capsule: 16 })[form] ?? 12
    readonly property real sheetX: leftward ? rail : 0
    readonly property real sheetWidth: width - rail
    readonly property rect desk: {
        const top = form === "islands" ? crown + gap : railed ? crown + gap : crown;
        return Qt.rect(sheetX + margin, top, sheetWidth - margin * 2, height - top - margin);
    }
}
