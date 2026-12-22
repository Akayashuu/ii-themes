import QtQuick
import qs.modules.kit.core

MachineStage {
    radius: 14

    MachineWorld {
        id: post
        readonly property var skin: Style.skin
        implicitHeight: Math.max(396, plates.y + plates.height + 12)

        PixelText {
            x: 15
            y: 15
            text: post.machine.name
            color: post.skin.sky
            shade: post.skin.skyShade
        }
        PixelText {
            anchors.right: parent.right
            anchors.rightMargin: 15
            y: 15
            text: post.machine.status
            color: post.skin.skyDim
            shade: post.skin.skyShade
        }

        Column {
            x: 15
            y: 44
            width: parent.width - 30
            spacing: 7

            PixelText {
                pixelSize: 5
                text: post.lead.headline.value
                color: post.tone(post.lead, post.skin.sky)
                shade: post.skin.skyShade
            }
            KitLabel {
                width: parent.width
                elide: Text.ElideRight
                font.weight: Font.DemiBold
                color: post.skin.sky
                style: Text.Raised
                styleColor: post.skin.skyShade
                text: `${post.lead.headline.unit ?? ""} ${post.lead.caption}`.trim()
            }
        }

        Column {
            id: plates
            x: 12
            y: post.skin.clearing
            width: parent.width - 24
            spacing: post.skin.gap

            Repeater {
                model: [post.others, post.disks].filter(readings => readings.length > 0)
                delegate: Plate {
                    id: shelf
                    required property var modelData
                    required property int index
                    width: plates.width
                    place: index
                    hot: modelData.some(reading => reading.warning)

                    Repeater {
                        model: shelf.modelData
                        delegate: Item {
                            id: row
                            required property var modelData
                            width: parent.width
                            height: 18

                            KitLabel {
                                width: 70
                                elide: Text.ElideMiddle
                                font.pixelSize: 12
                                color: post.skin.ink
                                text: row.modelData.label
                            }
                            Meter {
                                x: 78
                                y: 4
                                width: parent.width - 190
                                ratio: row.modelData.ratio
                                ink: post.tone(row.modelData, post.skin.glow)
                            }
                            KitLabel {
                                anchors.right: parent.right
                                font.pixelSize: 12
                                color: post.tone(row.modelData, post.skin.ink)
                                text: row.modelData.summary
                            }
                        }
                    }
                }
            }
        }
    }
}
