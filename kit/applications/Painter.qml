import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import qs.modules.common
import qs.modules.kit.core
import qs.modules.kit.outfit

Scope {
    id: root
    readonly property bool themed: Surfaces.themed("applications") && !Style.theme.followsShell
    readonly property string brush: Quickshell.shellPath("modules/kit/applications/paint.py")
    readonly property string generated: `${Directories.state}/user/generated`
    readonly property string colours: JSON.stringify(Object.entries(Outfit.palette).filter(([, tone]) => typeof tone !== "boolean").reduce((named, [name, tone]) => {
        named[name.charAt(2).toLowerCase() + name.slice(3)] = `${tone}`;
        return named;
    }, { frame: Style.skin.frame.map(tone => `${Qt.color(tone)}`) }))

    onThemedChanged: settling.restart()
    onColoursChanged: settling.restart()

    Timer {
        id: settling
        interval: 1500
        running: true
        onTriggered: {
            if (!Settings.ready || painting.running) {
                restart();
                return;
            }
            painting.command = ["python3", "-B", root.brush].concat(root.themed ? ["paint", root.colours] : ["restore"]);
            painting.running = true;
        }
    }

    Process {
        id: painting
        stderr: StdioCollector {
            onStreamFinished: {
                if (text)
                    console.warn("[ii-machines] applications:", text);
            }
        }
    }

    Instantiator {
        model: ["material_colors.scss", "colors.json"]
        delegate: FileView {
            required property string modelData
            path: `${root.generated}/${modelData}`
            watchChanges: true
            printErrors: false
            onFileChanged: {
                reload();
                settling.restart();
            }
        }
    }

    Connections {
        target: Hyprland

        function onRawEvent(event) {
            if (event.name === "configreloaded")
                settling.restart();
        }
    }
}
