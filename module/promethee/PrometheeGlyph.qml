import QtQuick
import QtQuick.Shapes
import qs.modules.common
import qs.modules.kit.core

Item {
    id: root
    property real size: 22
    readonly property bool wrapping: Promethee.elapsed % 60 < 2

    property color accent: {
        if (!Promethee.available)
            return Style.barDim;
        if (Promethee.paused)
            return Style.dressed ? Style.skin.dim : Appearance.m3colors.m3tertiary;
        return Promethee.running ? Style.barGlow : Style.barInk;
    }

    readonly property string glyph: {
        if (!Promethee.available)
            return "bolt";
        if (Promethee.paused)
            return "pause";
        return Promethee.running ? "local_fire_department" : "play_arrow";
    }

    implicitWidth: root.size
    implicitHeight: root.size

    Behavior on accent {
        animation: Appearance.animation.elementMoveFast.colorAnimation.createObject(this)
    }

    Rectangle {
        anchors.fill: parent
        radius: width / 2
        color: root.accent
        opacity: Promethee.running ? 0.14 : 0

        Behavior on opacity {
            NumberAnimation { duration: 250; easing.type: Easing.OutCubic }
        }
    }

    PrometheeMark {
        anchors.centerIn: parent
        size: root.size - 7
        color: root.accent
        substitute: root.glyph
        opacity: !Promethee.available ? 0.55 : Promethee.running ? 1 : 0.85

        Behavior on opacity {
            NumberAnimation { duration: 250; easing.type: Easing.OutCubic }
        }
    }

    Shape {
        anchors.fill: parent
        visible: Promethee.running
        asynchronous: true
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: Qt.alpha(root.accent, 0.22)
            strokeWidth: 2
            fillColor: "transparent"

            PathAngleArc {
                centerX: root.size / 2
                centerY: root.size / 2
                radiusX: (root.size - 1.5) / 2
                radiusY: (root.size - 1.5) / 2
                startAngle: -90
                sweepAngle: 360
            }
        }

        ShapePath {
            strokeColor: root.accent
            strokeWidth: 2
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap

            PathAngleArc {
                centerX: root.size / 2
                centerY: root.size / 2
                radiusX: (root.size - 1.5) / 2
                radiusY: (root.size - 1.5) / 2
                startAngle: -90
                sweepAngle: (Promethee.elapsed % 60) / 60 * 360

                Behavior on sweepAngle {
                    enabled: !root.wrapping
                    NumberAnimation { duration: 400; easing.type: Easing.OutCubic }
                }
            }
        }
    }
}
