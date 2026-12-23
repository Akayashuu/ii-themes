import QtQuick
import qs.modules.common.widgets
import qs.modules.kit.core

StyledToolTip {
    id: root

    contentItem: Item {
        implicitWidth: plate.width
        implicitHeight: plate.height

        Slab {
            id: plate
            width: words.implicitWidth + root.horizontalPadding * 2
            height: words.implicitHeight + root.verticalPadding * 2
            opacity: root.internalVisibleCondition ? 1 : 0
            color: Tones.blend(Style.barGround, Style.skin.ink, 0.2)

            Behavior on opacity {
                enabled: Style.animated
                NumberAnimation {
                    duration: 120
                }
            }

            KitLabel {
                id: words
                anchors.centerIn: parent
                font.pixelSize: Style.noteSize
                color: Style.skin.ink
                text: root.text
            }
        }
    }
}
