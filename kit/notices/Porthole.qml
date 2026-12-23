import QtQuick
import Quickshell.Widgets
import qs.modules.kit.controls
import qs.modules.kit.core

Slot {
    id: root
    required property var vitals
    required property string picture
    required property string icon
    required property string summary
    property bool scenic: true

    name: scenic ? "notices.emblem" : ""
    given: ({ vitals, picture, icon, summary })
    fallback: scenic && Style.scene ? animated : plain

    property Component animated: Component {
        ClippingRectangle {
            id: porthole
            required property var vitals
            required property string picture
            required property string icon
            required property string summary

            implicitWidth: 78
            implicitHeight: 78
            radius: Style.skin.radius
            color: Style.card

            KitScene {
                x: (parent.width - width) / 2
                width: 270
                height: 78
                module: "notices"
                vitals: porthole.vitals
            }
            Slab {
                x: parent.width - width - 3
                y: parent.height - height - 3
                width: 32
                height: 32
                raised: false
                color: Style.barGround

                NoticeIcon {
                    anchors.centerIn: parent
                    picture: porthole.picture
                    icon: porthole.icon
                    summary: porthole.summary
                }
            }
        }
    }

    property Component plain: Component {
        Item {
            property var vitals
            property alias picture: portrait.picture
            property alias icon: portrait.icon
            property alias summary: portrait.summary

            implicitWidth: 44
            implicitHeight: 44

            NoticeIcon {
                id: portrait
                width: 44
                height: 44
            }
        }
    }
}
