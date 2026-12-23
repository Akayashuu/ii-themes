import QtQuick
import qs.modules.kit.core

Item {
    id: root
    required property var departure
    required property var vitals
    readonly property int rim: 28

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        height: heading.height + cells.height + counsel.height + root.rim * 2
        color: Style.barGround

        Rectangle {
            width: parent.width
            height: 4
            color: Style.skin.glow
        }
        Item {
            id: heading
            x: root.rim
            width: parent.width - x * 2
            height: 68

            KitLabel {
                anchors.verticalCenter: parent.verticalCenter
                font.pixelSize: 20
                font.weight: Font.Bold
                color: Style.skin.ink
                text: Style.skin.word("session", Lang.tr("Session"))
            }
        }

        Row {
            id: cells
            readonly property real cell: parent.width / root.departure.choices.length
            anchors.top: heading.bottom
            height: Math.round(Math.min(cell * 0.8, 200))

            Repeater {
                model: root.departure.choices.length
                delegate: SessionChoice {
                    id: choice
                    required property int index
                    readonly property color face: chosen ? Style.skin.facing(Style.skin.glow) : Style.skin.ink
                    departure: root.departure
                    place: index
                    width: cells.cell
                    height: cells.height

                    Rectangle {
                        anchors.fill: parent
                        color: Qt.alpha(Style.skin.ink, choice.containsMouse ? 0.14 : 0.05)
                    }
                    Rectangle {
                        width: parent.width
                        height: choice.chosen ? parent.height : 0
                        anchors.bottom: parent.bottom
                        color: Style.skin.glow

                        Behavior on height {
                            enabled: Style.animated
                            NumberAnimation {
                                duration: 140
                                easing.type: Easing.OutCubic
                            }
                        }
                    }
                    KitIcon {
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: Math.round(parent.height * 0.24)
                        name: choice.entry.icon
                        grain: 4
                        iconSize: 46
                        lively: choice.lit
                        color: choice.face
                    }
                    KitLabel {
                        x: 12
                        anchors.top: parent.top
                        anchors.topMargin: Math.round(parent.height * 0.62)
                        width: parent.width - x * 2
                        horizontalAlignment: Text.AlignHCenter
                        wrapMode: Text.Wrap
                        font.pixelSize: 15
                        font.weight: Font.DemiBold
                        color: choice.face
                        text: choice.entry.title
                    }
                }
            }
        }

        Rectangle {
            anchors.top: cells.bottom
            width: root.departure.leaving ? parent.width : 0
            height: 4
            color: Style.skin.glow

            Behavior on width {
                enabled: Style.animated && root.departure.leaving
                NumberAnimation {
                    duration: root.departure.farewell
                }
            }
        }
        SessionCounsel {
            id: counsel
            x: root.rim
            anchors.top: cells.bottom
            anchors.topMargin: root.rim
            width: parent.width - x * 2
            alignment: Text.AlignLeft
            departure: root.departure
        }
    }
}
