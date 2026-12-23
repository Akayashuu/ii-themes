import QtQuick
import qs.modules.kit.core
import qs.modules.kit.wallpaper

Item {
    id: root
    required property var departure
    required property var vitals
    readonly property int margin: 22
    readonly property int line: 50

    Bezel {
        id: cabinet
        anchors.centerIn: parent
        width: Math.min(root.width - 80, 1080)
        height: list.y + list.height + root.margin

        Rectangle {
            id: marquee
            x: 8
            y: 8
            width: parent.width - 16
            height: 58
            radius: cabinet.notch ? 0 : 14
            color: Style.skin.glow

            PixelText {
                anchors.centerIn: parent
                pixelSize: 4
                color: Style.skin.facing(Style.skin.glow)
                text: Style.skin.word("session", Lang.tr("Session"))
            }
        }

        Vista {
            id: glass
            x: root.margin
            y: list.y
            width: parent.width - list.width - root.margin * 3
            height: list.height - counsel.height - 16
            clip: true
            vitals: root.vitals
        }
        Rectangle {
            anchors.fill: glass
            color: "transparent"
            border.width: cabinet.notch || 1
            border.color: Style.skin.edge
        }
        SessionCounsel {
            id: counsel
            anchors.top: glass.bottom
            anchors.topMargin: 16
            x: root.margin
            width: glass.width
            departure: root.departure
        }

        Column {
            id: list
            anchors.right: parent.right
            anchors.rightMargin: root.margin
            y: marquee.y + marquee.height + root.margin
            width: 470
            spacing: 4

            Repeater {
                model: root.departure.choices.length
                delegate: SessionChoice {
                    id: choice
                    required property int index
                    readonly property bool blinking: chosen && root.departure.leaving
                    readonly property color face: chosen ? Style.skin.facing(Style.skin.glow) : Style.skin.ink
                    departure: root.departure
                    place: index
                    width: list.width
                    height: root.line
                    opacity: parting ? 0.25 : 1

                    SequentialAnimation on opacity {
                        running: choice.blinking && Style.animated
                        loops: Animation.Infinite
                        PropertyAction {
                            value: 0.3
                        }
                        PauseAnimation {
                            duration: 110
                        }
                        PropertyAction {
                            value: 1
                        }
                        PauseAnimation {
                            duration: 110
                        }
                    }

                    Rectangle {
                        anchors.fill: parent
                        radius: cabinet.notch ? 0 : 10
                        color: choice.chosen ? Style.skin.glow : Qt.alpha(Style.skin.ink, choice.containsMouse ? 0.14 : 0)
                    }
                    PixelSprite {
                        x: 14
                        anchors.verticalCenter: parent.verticalCenter
                        visible: choice.chosen
                        frames: [["#...", "##..", "###.", "####", "###.", "##..", "#..."]]
                        pixelSize: 2
                        color: choice.face
                    }
                    KitIcon {
                        x: 36
                        anchors.verticalCenter: parent.verticalCenter
                        name: choice.entry.icon
                        iconSize: 26
                        lively: choice.lit
                        color: choice.face
                    }
                    KitLabel {
                        x: 78
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - x - 12
                        elide: Text.ElideRight
                        font.pixelSize: 17
                        font.weight: Font.Bold
                        color: choice.face
                        text: choice.entry.title
                    }
                }
            }
        }
    }
}
