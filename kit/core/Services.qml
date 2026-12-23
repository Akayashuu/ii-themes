import QtQuick
import Quickshell

Variants {
    model: Plugs.into("shell")

    Plug {
        required property string modelData
        module: modelData
        outlet: "shell"
    }
}
