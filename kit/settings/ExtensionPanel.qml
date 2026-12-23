import QtQuick
import qs.modules.kit.core
import qs.modules.kit.sidebar

Panel {
    id: root
    required property string module
    readonly property var places: Object.keys(Modules.plugsOf(module)).filter(outlet => Modules.outlets[outlet].title)

    title: Modules.titleOf(module)

    Repeater {
        model: root.places
        delegate: SideToggle {
            required property string modelData
            icon: Modules.iconOf(root.module)
            name: Lang.tr(Modules.outlets[modelData].title)
            note: lit ? Lang.tr("Visible") : Lang.tr("Hidden")
            lit: Plugs.shows(root.module, modelData)
            onToggled: on => Plugs.show(root.module, modelData, on)
        }
    }
    Plug {
        width: parent.width
        visible: filled
        module: root.module
        outlet: "settings"
    }
}
