import QtQuick
import qs.modules.kit.core

Log {
    property real stamp
    property string message
    color: Style.muted
    text: `[${stamp.toFixed(6).padStart(12)}] ${message}`
}
