import QtQuick
import QtQuick.Controls
import Quickshell
import qs.modules.common
import qs.modules.common.functions
import qs.modules.kit.core
import qs.modules.kit.sidebar
import qs.modules.kit.wallpaper

ApplicationWindow {
    id: root
    property int current: 0
    property int shown: 0
    property bool copied: false
    readonly property var skin: Style.skin
    readonly property bool slim: width < 1000
    readonly property int skyline: Math.min(Style.panoramic ? skin.clearing : 142, Math.round(height * 0.3))
    readonly property string iiConfig: FileUtils.trimFileProtocol(Directories.shellConfigPath)
    readonly property string configPath: pages[current].own ? Settings.path : iiConfig
    readonly property var pages: [
        { name: "Thème", icon: "palette", content: themePage, own: true },
        { name: "Rapide", icon: "bolt", content: quickPage },
        { name: "Général", icon: "apps", source: "GeneralConfig" },
        { name: "Barre", icon: "video_settings", source: "BarConfig" },
        { name: "Fond d'écran", icon: "wallpaper", source: "BackgroundConfig" },
        { name: "Interface", icon: "desktop_windows", source: "InterfaceConfig" },
        { name: "Services", icon: "settings", source: "ServicesConfig" },
        { name: "Avancé", icon: "handyman", source: "AdvancedConfig" },
        { name: "À propos", icon: "info", source: "About" }
    ]

    visible: true
    title: "illogical-impulse Settings"
    minimumWidth: 880
    minimumHeight: 500
    width: 1180
    height: 860
    color: Style.card
    font.family: Style.family
    onClosing: {
        Settings.flush();
        Qt.quit();
    }
    onCurrentChanged: turning.restart()
    Component.onCompleted: {
        Outfit.worn = true;
        Config.readWriteDelay = 0;
    }

    function turn(step) {
        current = (current + step + pages.length) % pages.length;
    }

    Shortcut {
        sequences: ["Ctrl+PgDown", "Ctrl+Tab"]
        onActivated: root.turn(1)
    }
    Shortcut {
        sequences: ["Ctrl+PgUp", "Ctrl+Shift+Tab"]
        onActivated: root.turn(-1)
    }

    Component {
        id: themePage
        ThemePage {}
    }
    Component {
        id: quickPage
        QuickPage {}
    }
    Component {
        id: foreignPage
        ForeignPage {
            source: root.pages[root.shown].source ? Qt.resolvedUrl(`../../settings/${root.pages[root.shown].source}.qml`) : ""
        }
    }

    Timer {
        id: forgetting
        interval: 1500
        onTriggered: root.copied = false
    }

    SequentialAnimation {
        id: turning
        NumberAnimation {
            target: stage
            property: "opacity"
            to: 0
            duration: Style.animated ? 90 : 0
        }
        ScriptAction {
            script: root.shown = root.current
        }
        ParallelAnimation {
            NumberAnimation {
                target: stage
                property: "opacity"
                to: 1
                duration: Style.animated ? 180 : 0
            }
            NumberAnimation {
                target: stage
                property: "slide"
                from: Style.animated ? 18 : 0
                to: 0
                duration: Style.animated ? 180 : 0
                easing.type: Easing.OutCubic
            }
        }
    }

    Panorama {
        anchors.fill: parent
        radius: 0
        vitals: Climate.vitals
        relief: Climate.relief
        module: "sidebar"

        Loader {
            y: 52
            width: parent.width
            height: 90
            active: !Style.panoramic
            sourceComponent: KitScene {
                module: "sidebar"
                vitals: Climate.vitals
            }
        }

        PixelText {
            x: 22
            y: 20
            text: "Paramètres"
            color: root.skin.sky
            shade: root.skin.skyShade
        }
        PixelText {
            x: 22
            y: 46
            pixelSize: 4
            text: root.pages[root.current].name
            color: root.skin.sky
            shade: root.skin.skyShade
        }

        Row {
            anchors.right: parent.right
            anchors.rightMargin: 16
            y: 14
            spacing: 6

            SideButton {
                icon: "edit"
                text: "Fichier de configuration"
                hint: `Ouvrir ${root.configPath}`
                onClicked: Qt.openUrlExternally(`file://${root.configPath}`)
            }
            SideButton {
                icon: root.copied ? "check" : "content_copy"
                text: root.copied ? "Copié" : "Copier le chemin"
                hint: root.configPath
                onClicked: {
                    Quickshell.clipboardText = root.configPath;
                    root.copied = true;
                    forgetting.restart();
                }
            }
            SideButton {
                visible: Config.options.windows.showTitlebar
                icon: "close"
                hint: "Fermer"
                tone: Style.alert
                onClicked: root.close()
            }
        }

        Plate {
            id: rail
            x: 16
            y: root.skyline
            width: root.slim ? 42 + root.skin.padding * 2 : 200
            height: Math.min(implicitHeight, parent.height - y - 16)

            Sheet {
                width: parent.width
                height: Math.min(contentHeight, root.height - root.skyline - 16 - root.skin.padding * 2)
                contentHeight: entries.height

                Column {
                    id: entries
                    width: parent.width
                    spacing: 4

                    Repeater {
                        model: root.pages
                        delegate: NavButton {
                            required property var modelData
                            required property int index
                            width: entries.width
                            icon: modelData.icon
                            text: modelData.name
                            slim: root.slim
                            lit: root.current === index
                            onClicked: root.current = index
                        }
                    }
                }
            }
        }

        Loader {
            id: stage
            property real slide: 0
            x: rail.x + rail.width + root.skin.gap
            y: root.skyline + slide
            width: parent.width - x - 16
            height: parent.height - root.skyline
            active: Config.ready && Settings.ready
            sourceComponent: root.pages[root.shown].content ?? foreignPage
        }
    }
}
