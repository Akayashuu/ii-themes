import QtQuick
import qs.modules.kit.core
import qs.modules.kit.wallpaper

Slot {
    name: "overview.scene"
    given: ({ vitals: Climate.vitals, relief: Climate.relief })
    fallback: Component {
        Wallpaper {
            property var vitals
            property var relief
            deserted: true
            hidden: false
        }
    }
}
