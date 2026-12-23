import QtQuick
import qs.modules.kit.core

Dress {
    Override {
        slot: "probe.badge"

        Item {
            required property bool lit
            readonly property string wears: "grok"
        }
    }
}
