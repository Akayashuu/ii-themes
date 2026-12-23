import QtQuick
import qs.modules.kit.core

Item {
    id: root
    required property WingPlan plan
    property string title: ""
    property string status: ""
    property real reserved: 36
    readonly property bool terse: plan.terse
    readonly property color ink: plan.form === "capsule" ? Style.skin.glow : Style.skin.sky
    readonly property color shade: plan.form === "capsule" ? "transparent" : Style.skin.skyShade
    readonly property real room: plan.sheetWidth - reserved

    x: plan.sheetX + 18
    y: terse ? 14 : 20

    PixelText {
        id: caption
        text: root.status
        pixelSize: root.terse ? 1 : 2
        color: root.plan.form === "capsule" ? Style.skin.dim : root.ink
        shade: root.shade
    }
    PixelText {
        y: root.terse ? 12 : 26
        pixelSize: Math.max(2, Math.min(root.terse ? 3 : 4, Math.floor(root.room / (glyphs.length + 1))))
        text: root.title
        color: root.ink
        shade: root.shade
    }
}
