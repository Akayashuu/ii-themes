import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import qs.modules.common
import qs.modules.kit.core
import qs.modules.kit.outfit

Scope {
    id: root
    readonly property bool ours: !Style.theme.followsShell
    readonly property var dressed: ({ applications: ours && Surfaces.themed("applications"), terminal: ours && Surfaces.themed("terminal") })
    readonly property TerminalPrompt prompt: Style.theme.prompt
    readonly property string brush: Quickshell.shellPath("modules/kit/applications/paint.py")
    readonly property string generated: `${Directories.state}/user/generated`
    readonly property var palette: Object.entries(Outfit.palette).filter(([, tone]) => typeof tone !== "boolean").reduce((named, [name, tone]) => {
        named[name.charAt(2).toLowerCase() + name.slice(3)] = `${tone}`;
        return named;
    }, {})
    readonly property string order: JSON.stringify({
        surfaces: dressed,
        palette,
        sheet: { background: `${Style.card}`, onBackground: `${Style.text}` },
        frame: written(Style.skin.frame),
        theme: { name: Style.name, title: Themes.titleOf(Style.name), animated: Style.animated },
        prompt: { edge: prompt.edge, linked: prompt.linked, glyph: prompt.glyph, trouble: prompt.trouble, inks: written(prompt.inks) }
    })
    property string photographed: ""

    function written(tones) {
        return tones.map(tone => `${Qt.color(tone)}`);
    }

    onOrderChanged: {
        photographed = "";
        settling.restart();
    }

    Timer {
        id: settling
        interval: 1500
        running: true
        onTriggered: {
            if (!Settings.ready || painting.running || studio.busy) {
                restart();
                return;
            }
            painting.command = ["python3", "-B", root.brush].concat(["paint", root.order]);
            painting.running = true;
        }
    }

    Studio {
        id: studio
        onDeveloped: settling.restart()
    }

    Process {
        id: painting
        stdout: StdioCollector {
            onStreamFinished: {
                if (text && root.photographed !== text) {
                    root.photographed = text;
                    studio.shoot(text.trim());
                }
            }
        }
        stderr: StdioCollector {
            onStreamFinished: {
                if (text)
                    console.warn("[ii-themes] applications:", text);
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
