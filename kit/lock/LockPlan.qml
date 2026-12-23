import QtQuick
import qs.modules.kit.core

QtObject {
    id: root
    required property Item stage
    required property Item clock
    required property Item outlet
    required property Item desk
    readonly property string form: Style.panelForm
    readonly property bool framed: form !== "horizon"
    readonly property bool sided: form === "strip"
    readonly property int letters: 6 * Math.max(5, clock.digits)
    readonly property int rim: ({ islands: 40, capsule: 22, strip: 48 })[form] ?? 0
    readonly property real breadth: Math.min(stage.width - 32, ({ islands: 520, capsule: 640, strip: 560 })[form] ?? 470)
    readonly property int swell: Math.max(6, Math.round(stage.height / 62))
    readonly property int grain: framed ? Math.max(4, Math.min(swell, Math.floor((breadth - rim * 2 - 24) / letters))) : swell
    readonly property real notice: outlet.height > 0 ? outlet.height + grain : 0
    readonly property real gap: form === "capsule" ? 14 : 6
    readonly property real keel: form === "capsule" ? 16 : 0
    readonly property real crown: form === "capsule" ? 66 : 0
    readonly property real dial: clock.height + rim * 2 + (form === "islands" ? notice : 0)
    readonly property real tower: crown + dial + (form === "capsule" ? notice : 0) + gap + desk.height + keel
    readonly property real top: Math.max(8, Math.round((stage.height - tower) / 2))
    readonly property real left: sided ? 0 : Math.round((stage.width - breadth) / 2)

    readonly property rect sheet: sided ? Qt.rect(0, 0, breadth, stage.height) : Qt.rect(left, top, breadth, tower)
    readonly property rect face: sided ? Qt.rect(rim, Math.round(stage.height * 0.12), breadth - rim * 2, clock.height)
        : form === "capsule" ? Qt.rect(rim, crown, breadth - rim * 2, dial)
        : Qt.rect(0, 0, breadth, dial)

    readonly property real deskX: left + (sided || form === "capsule" ? rim : 0)
    readonly property real deskWidth: breadth - (deskX - left) * 2
    readonly property real clockX: sided ? rim : Math.round((stage.width - clock.width) / 2)
    readonly property real outletX: sided ? rim : Math.round((stage.width - outlet.width) / 2)
    readonly property real clockY: !framed ? Math.round(stage.height * 0.1) : sided ? face.y : top + face.y + rim
    readonly property real outletY: clockY + clock.height + grain + (form === "capsule" ? rim : 0)
    readonly property real deskY: framed && !sided ? sheet.y + tower - desk.height - keel : Math.round(stage.height * 0.95 - desk.height)
}
