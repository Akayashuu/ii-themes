import QtQuick
import qs.modules.kit.core
import qs.modules.kit.sidebar

Item {
    id: root
    property var inks: []
    readonly property string accent: Settings.values.accent
    readonly property bool wrong: field.text !== "" && !/^#[0-9a-fA-F]{6}$/.test(field.text)

    width: parent?.width ?? 0
    implicitHeight: line.y + line.height

    KitLabel {
        y: root.width < 520 ? 0 : 7
        font.weight: Font.Bold
        color: Style.skin.ink
        text: "Couleur d'accent"
    }

    Flow {
        id: line
        x: root.width < 520 ? 0 : 170
        y: root.width < 520 ? 22 : 0
        width: parent.width - x
        spacing: 6

        SideButton {
            text: "Du thème"
            lit: root.accent === ""
            onClicked: Settings.save({ accent: "" })
        }

        Repeater {
            model: root.inks
            delegate: MouseArea {
                id: drop
                required property string modelData
                width: 30
                height: 30
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: Settings.save({ accent: modelData })

                Slab {
                    anchors.fill: parent
                    pressed: drop.pressed
                    color: drop.containsMouse ? Qt.lighter(drop.modelData, 1.15) : drop.modelData
                }
                KitIcon {
                    anchors.centerIn: parent
                    visible: root.accent.toLowerCase() === drop.modelData
                    name: "check"
                    iconSize: 18
                    lively: false
                    color: Style.skin.brightness(Qt.color(drop.modelData)) > 0.5 ? "#141414" : "#ffffff"
                }
            }
        }

        SideField {
            id: field
            width: 110
            implicitHeight: 30
            height: 30
            label: root.accent || "#rrggbb"
            onSubmitted: {
                if (root.wrong || text === "")
                    return;
                Settings.save({ accent: text.toLowerCase() });
                text = "";
            }
        }
        KitLabel {
            visible: root.wrong && !field.typing
            height: 30
            verticalAlignment: Text.AlignVCenter
            color: Style.alert
            text: "Six chiffres hexadécimaux, par exemple #df633a"
        }
    }
}
