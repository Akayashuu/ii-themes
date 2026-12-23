import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Widgets
import qs
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.kit.core
import qs.services

MouseArea {
    id: root
    readonly property int current: Hyprland.monitorFor(QsWindow.window?.screen)?.activeWorkspace?.id ?? 1
    readonly property var numbers: Array.from(new Set([current, ...Hyprland.workspaces.values.map(space => space.id)]))
        .filter(number => number > 0)
        .sort((left, right) => left - right)
    readonly property int vacant: {
        let number = 1;
        while (numbers.includes(number))
            number++;
        return number;
    }
    readonly property int cell: numbers.length > 7 ? 28 : 34

    readonly property bool vertical: Style.vertical

    implicitWidth: strip.implicitWidth
    implicitHeight: strip.implicitHeight
    acceptedButtons: Qt.RightButton | Qt.BackButton
    onPressed: event => {
        if (event.button === Qt.RightButton)
            GlobalStates.overviewOpen = !GlobalStates.overviewOpen;
        else
            Hyprland.dispatch(`hl.dsp.workspace.toggle_special("special")`);
    }
    onWheel: event => {
        if (event.angleDelta.y !== 0)
            Hyprland.dispatch(`hl.dsp.focus({workspace = "r${event.angleDelta.y < 0 ? "+1" : "-1"}"})`);
    }

    function visit(number) {
        Hyprland.dispatch(`hl.dsp.focus({ workspace = ${number} })`);
    }

    Grid {
        id: strip
        columns: root.vertical ? 1 : root.numbers.length + 1
        spacing: 2

        Repeater {
            model: ScriptModel {
                values: root.numbers
            }
            delegate: MouseArea {
                id: space
                required property int modelData
                readonly property bool current: modelData === root.current
                readonly property var tenant: HyprlandData.biggestWindowForWorkspace(modelData)
                width: root.vertical ? root.width : tenant ? 54 : 28
                height: root.vertical ? root.cell : 28
                hoverEnabled: true
                onClicked: root.visit(modelData)

                Rectangle {
                    anchors.fill: parent
                    radius: Style.pixelated ? Math.min(6, Style.skin.radius) : 10
                    color: space.current ? Style.skin.glow : Qt.alpha(Style.skin.ink, space.containsMouse ? 0.12 : 0)
                }
                BarLabel {
                    x: space.tenant ? 8 : 0
                    width: space.tenant ? 16 : parent.width
                    height: parent.height
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    font.pixelSize: 15
                    font.weight: Font.Bold
                    color: space.current ? Style.barGround : Style.barSoft
                    text: Config.options.bar.workspaces.numberMap[space.modelData - 1] || space.modelData
                }
                IconImage {
                    x: 28
                    anchors.verticalCenter: parent.verticalCenter
                    visible: Boolean(space.tenant)
                    implicitSize: 22
                    source: space.tenant ? Quickshell.iconPath(AppSearch.guessIcon(space.tenant.class), "image-missing") : ""
                }
            }
        }

        BarButton {
            width: root.vertical ? root.width : 24
            height: root.vertical ? 24 : 28
            icon: "add"
            ink: Style.barSoft
            onClicked: root.visit(root.vacant)
        }
    }
}
