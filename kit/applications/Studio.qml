import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.modules.kit.core
import qs.modules.kit.wallpaper

Scope {
    id: root
    readonly property bool busy: folder !== ""
    readonly property int poses: Style.animated ? 48 : 1
    readonly property var calm: ({ name: "", awake: true, asleep: false, level: 0.5, agitation: 0.2, stormy: false })
    readonly property var hills: [0.35, 0.5, 0.62, 0.45, 0.3, 0.42, 0.66, 0.8, 0.6, 0.45, 0.55, 0.4]
    property string folder: ""

    signal developed()

    function shoot(destination) {
        folder = destination;
    }

    function finish() {
        folder = "";
        developed();
    }

    LazyLoader {
        active: root.busy

        PanelWindow {
            id: darkroom
            property int taken: 0

            implicitWidth: 1
            implicitHeight: 1
            exclusionMode: ExclusionMode.Ignore
            color: "transparent"
            mask: Region {}
            WlrLayershell.layer: WlrLayer.Background
            WlrLayershell.namespace: "quickshell:ii-themes-studio"

            function keep(subject, name, next) {
                subject.grabToImage(shot => {
                    shot.saveToFile(`${root.folder}/${name}.ppm`);
                    next();
                });
            }

            function capture() {
                const pose = `${taken++}`.padStart(3, "0");
                keep(postcard, pose, () => {
                    if (pose === `${root.poses - 1}`.padStart(3, "0"))
                        keep(landscape, "landscape", root.finish);
                });
            }

            Vista {
                id: landscape
                width: Math.round(height * 16 / 9)
                height: Style.theme.definition
                vitals: root.calm
                relief: root.hills
            }

            Rectangle {
                id: postcard
                width: 660
                height: 198
                color: Style.card
                clip: true

                Backdrop {
                    anchors.fill: parent
                    vitals: root.calm
                    relief: root.hills
                    module: Style.theme.outlook
                }
                Loader {
                    anchors.fill: parent
                    active: !Style.panoramic
                    sourceComponent: KitScene {
                        module: "sidebar"
                        vitals: root.calm
                    }
                }
            }

            Timer {
                running: true
                interval: 1500
                onTriggered: rolling.start()
            }

            Timer {
                id: rolling
                interval: 100
                repeat: true
                triggeredOnStart: true
                running: false
                onTriggered: {
                    if (darkroom.taken < root.poses)
                        darkroom.capture();
                    else
                        stop();
                }
            }
        }
    }
}
