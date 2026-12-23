import QtQuick
import qs.modules.common
import qs.modules.kit.core
import qs.modules.kit.promethee

Dress {
    Override {
        slot: "promethee.badge"

        Item {
            implicitWidth: Style.vertical ? Appearance.sizes.verticalBarWidth : nap.implicitWidth
            implicitHeight: nap.implicitHeight

            Grid {
                id: nap
                anchors.centerIn: parent
                columns: Style.vertical ? 1 : 2
                spacing: Style.dressed ? 4 : Style.vertical ? 1 : 7
                horizontalItemAlignment: Grid.AlignHCenter
                verticalItemAlignment: Grid.AlignVCenter

                PixelSprite {
                    readonly property var ears: ["..##......##..", ".####....####.", ".############.", ".############.", "##############"]
                    readonly property var chin: ["##############", "##############", ".############.", "...########..."]
                    color: Promethee.available ? Style.theme.coats.orange : Style.muted
                    interval: 900
                    frames: Promethee.running
                        ? [[...ears, "###..####..###", "##.##.##.##.##", ...chin], [...ears, "##############", "##...####...##", ...chin]]
                        : [[...ears, "##############", "##...####...##", ...chin]]
                }
                KitLabel {
                    font.pixelSize: Style.dressed ? 15 : 12
                    font.weight: Font.Bold
                    color: Style.dressed ? Style.skin.ink : Style.theme.coats.orange
                    text: Style.vertical ? Promethee.formatCompact(Promethee.session ? Promethee.elapsed : Promethee.todaySeconds) : Promethee.summary
                }
            }
        }
    }
}
