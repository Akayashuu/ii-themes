import QtQuick
import qs.modules.kit.core
import qs.modules.kit.sidebar

Field {
    id: root
    property var inks: []
    readonly property string accent: Settings.values.accent
    readonly property bool wrong: field.text !== "" && !/^#[0-9a-fA-F]{6}$/.test(field.text)

    name: "Couleur d'accent"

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
            width: Style.controlHeight
            height: Style.controlHeight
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
        width: 130
        height: Style.controlHeight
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
        height: Style.controlHeight
        verticalAlignment: Text.AlignVCenter
        color: Style.alert
        text: "Six chiffres hexadécimaux, par exemple #df633a"
    }
}
