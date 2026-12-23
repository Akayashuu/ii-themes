import QtQuick
import qs.modules.kit.core
import qs.modules.kit.wallpaper

Item {
    id: root
    required property var departure
    required property var vitals
    readonly property int gap: 14
    readonly property int columns: departure.breadth
    readonly property int breadth: Math.round(Math.min(230, (width - 120) / columns - gap))
    readonly property int rise: Math.round(breadth * 0.76)

    Vista {
        anchors.fill: parent
        vitals: root.vitals
    }

    component Island: Rectangle {
        radius: Style.skin.radius
        color: Style.barGround
        border.width: Math.max(1, Style.skin.border)
        border.color: Style.skin.edge
    }

    Column {
        anchors.centerIn: parent
        spacing: root.gap

        Island {
            width: heading.implicitWidth + 44
            height: 54

            PixelText {
                id: heading
                anchors.centerIn: parent
                pixelSize: 3
                color: Style.skin.glow
                text: Style.skin.word("session", Lang.tr("Session"))
            }
        }

        Grid {
            columns: root.columns
            spacing: root.gap

            Repeater {
                model: root.departure.choices.length
                delegate: SessionChoice {
                    id: choice
                    required property int index
                    readonly property color face: chosen ? Style.skin.facing(Style.skin.glow) : Style.skin.ink
                    departure: root.departure
                    place: index
                    width: root.breadth
                    height: root.rise
                    opacity: parting ? 0 : 1
                    scale: parting ? 0.8 : 1

                    Behavior on opacity {
                        enabled: Style.animated
                        NumberAnimation {
                            duration: 320 + 60 * choice.index
                        }
                    }
                    Behavior on scale {
                        enabled: Style.animated
                        NumberAnimation {
                            duration: 320 + 60 * choice.index
                            easing.type: Easing.InCubic
                        }
                    }

                    Island {
                        anchors.fill: parent
                        color: choice.chosen ? Style.skin.glow : Qt.tint(Style.barGround, Qt.alpha(Style.skin.ink, choice.containsMouse ? 0.14 : 0))
                    }
                    KitIcon {
                        x: 20
                        y: 20
                        name: choice.entry.icon
                        grain: 4
                        iconSize: 44
                        lively: choice.lit
                        color: choice.face
                    }
                    KitLabel {
                        x: 20
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 18
                        width: parent.width - 40
                        wrapMode: Text.Wrap
                        font.pixelSize: 16
                        font.weight: Font.Bold
                        color: choice.face
                        text: choice.entry.title
                    }
                }
            }
        }

        Island {
            anchors.right: parent.right
            width: Math.min(parent.width, 460)
            height: counsel.implicitHeight + 28

            SessionCounsel {
                id: counsel
                anchors.centerIn: parent
                width: parent.width - 36
                departure: root.departure
            }
        }
    }
}
