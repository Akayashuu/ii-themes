import QtQuick
import qs.modules.common
import qs.modules.common.widgets

Item {
    id: root
    property real size: 16
    property color color

    implicitWidth: size
    implicitHeight: size

    MaterialSymbol {
        id: placeholder
        anchors.centerIn: parent
        visible: Crypto.stale || Crypto.loading
        iconSize: root.size
        color: root.color
        text: Crypto.stale ? "cloud_off" : "sync"

        RotationAnimator on rotation {
            running: Crypto.loading && !Crypto.stale
            from: 0
            to: 360
            duration: 1200
            loops: Animation.Infinite
            onRunningChanged: {
                if (!running)
                    placeholder.rotation = 0;
            }
        }
    }

    CryptoCoinIcon {
        anchors.fill: parent
        visible: !placeholder.visible
        coin: Crypto.active
        size: root.size
    }

    Rectangle {
        anchors {
            right: parent.right
            top: parent.top
            margins: -1
        }
        visible: Crypto.alerting
        width: 7
        height: 7
        radius: height / 2
        color: Appearance.colors.colError
        border.width: 1
        border.color: Appearance.colors.colLayer1

        SequentialAnimation on opacity {
            running: Crypto.alerting
            loops: Animation.Infinite
            NumberAnimation { to: 0.35; duration: 900; easing.type: Easing.InOutSine }
            NumberAnimation { to: 1; duration: 900; easing.type: Easing.InOutSine }
        }
    }
}
