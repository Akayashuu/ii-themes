import QtQuick
import qs.modules.kit.core
import qs.modules.kit.wallpaper

Slot {
    id: root
    required property var vitals

    name: "lock.scene"
    given: ({ vitals })
    fallback: Component {
        Vista {}
    }
}
