import QtQuick
import QtQuick.Controls
import Quickshell
import qs.modules.common
import qs.modules.common.functions
import qs.modules.common.widgets
import qs.modules.kit.controls
import qs.modules.kit.core
import qs.modules.kit.outfit

ApplicationWindow {
    id: root
    property int current: 0
    property int shown: 0
    property bool copied: false
    readonly property bool slim: width < 1040
    readonly property string iiConfig: FileUtils.trimFileProtocol(Directories.shellConfigPath)
    readonly property string configPath: pages[current].own ? Settings.path : iiConfig
    readonly property var pages: [
        { group: Lang.tr("Theme"), name: Lang.tr("Gallery"), icon: "palette", content: themePage, own: true },
        { name: Lang.tr("Look"), icon: "tune", content: outfitPage, own: true, note: Lang.tr("What wears the theme, and how.") },
        { name: Lang.tr("Extensions"), icon: "extension", content: extensionsPage, own: true, note: Lang.tr("What plugs into the shell, and where.") },
        { group: Lang.tr("System"), name: Lang.tr("Quick"), icon: "bolt", content: quickPage, note: Lang.tr("The settings you change most often.") },
        { name: Lang.tr("General"), icon: "apps", source: "GeneralConfig", note: Lang.tr("Sound, battery, language and time.") },
        { name: Lang.tr("Bar"), icon: "video_settings", source: "BarConfig", note: Lang.tr("Position, icons and buttons.") },
        { name: Lang.tr("Wallpaper"), icon: "wallpaper", source: "BackgroundConfig", note: Lang.tr("Motion, clock and weather.") },
        { name: Lang.tr("Interface"), icon: "desktop_windows", source: "InterfaceConfig", note: Lang.tr("Dock, lock screen, panels and overview.") },
        { name: Lang.tr("Services"), icon: "settings", source: "ServicesConfig", note: Lang.tr("AI, music, network and search.") },
        { name: Lang.tr("Advanced"), icon: "handyman", source: "AdvancedConfig", note: Lang.tr("Colours generated for the other applications.") },
        { name: Lang.tr("About"), icon: "info", content: aboutPage, note: Lang.tr("Who made what, and where to find it.") }
    ]

    visible: true
    title: "illogical-impulse Settings"
    minimumWidth: 880
    minimumHeight: 500
    width: 1280
    height: 880
    color: Outfit.base
    font.family: Style.family
    onClosing: {
        Settings.flush();
        Qt.quit();
    }
    onCurrentChanged: turning.restart()
    Component.onCompleted: {
        Style.roomy = true;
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
        id: outfitPage
        OutfitPage {}
    }
    Component {
        id: extensionsPage
        ExtensionsPage {}
    }
    Component {
        id: quickPage
        QuickPage {}
    }
    Component {
        id: aboutPage
        AboutPage {}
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

    Rectangle {
        anchors.fill: parent
        color: Outfit.base

        Rectangle {
            id: rail
            width: root.slim ? 68 : 236
            height: parent.height
            color: Outfit.shade(0.04)

            Rectangle {
                anchors.right: parent.right
                width: 1
                height: parent.height
                color: Outfit.shade(0.17)
            }

            StyledFlickable {
                x: 12
                y: 12
                width: parent.width - 25
                height: foot.y - y - 8
                clip: true
                contentHeight: entries.height

                Column {
                    id: entries
                    width: parent.width
                    spacing: 4

                    Repeater {
                        model: root.pages
                        delegate: Column {
                            id: entry
                            required property var modelData
                            required property int index
                            width: entries.width

                            Item {
                                visible: entry.modelData.group !== undefined
                                width: parent.width
                                height: root.slim ? entry.index === 0 ? 0 : 17 : 40

                                KitLabel {
                                    visible: !root.slim
                                    x: 12
                                    anchors.bottom: parent.bottom
                                    anchors.bottomMargin: 8
                                    font.pixelSize: Style.noteSize
                                    font.weight: Font.DemiBold
                                    color: Style.noteInk
                                    text: entry.modelData.group ?? ""
                                }
                                Rectangle {
                                    visible: root.slim && entry.index > 0
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: parent.width
                                    height: 1
                                    color: Outfit.shade(0.24)
                                }
                            }
                            KitEntry {
                                width: parent.width
                                icon: entry.modelData.icon
                                text: entry.modelData.name
                                slim: root.slim
                                lit: root.current === entry.index
                                onClicked: root.current = entry.index
                            }
                        }
                    }
                }
            }

            Column {
                id: foot
                x: 12
                y: parent.height - height - 12
                width: parent.width - 25
                spacing: 4

                KitEntry {
                    width: parent.width
                    icon: "edit"
                    text: Lang.tr("Open the config")
                    slim: root.slim
                    onClicked: Qt.openUrlExternally(`file://${root.configPath}`)
                }
                KitEntry {
                    width: parent.width
                    icon: root.copied ? "check" : "content_copy"
                    text: root.copied ? Lang.tr("Path copied") : Lang.tr("Copy its path")
                    slim: root.slim
                    onClicked: {
                        Quickshell.clipboardText = root.configPath;
                        root.copied = true;
                        forgetting.restart();
                    }
                }
            }
        }

        Banner {
            id: banner
            readonly property var page: root.pages[root.current]
            anchors.left: rail.right
            anchors.right: parent.right
            height: implicitHeight
            tall: root.current === 0
            lead: Lottery.active ? Lang.tr("Random, right now") : Lang.tr("Current theme")
            title: tall ? Themes.titleOf(Style.name) : page.name
            note: page.note ?? ""

            KitButton {
                icon: "chevron_left"
                hint: Lang.tr("Previous theme")
                enabled: !Settings.invalid
                onClicked: Gallery.step(-1)
            }
            KitButton {
                icon: "chevron_right"
                hint: Lang.tr("Next theme")
                enabled: !Settings.invalid
                onClicked: Gallery.step(1)
            }
            KitButton {
                icon: "shuffle"
                text: Lang.tr("Random")
                hint: Lang.tr("Changes the theme on its own")
                lit: Lottery.active
                enabled: !Settings.invalid
                onClicked: Gallery.shuffle(!Lottery.active)
            }
        }

        KitButton {
            visible: Config.options.windows.showTitlebar
            anchors.right: parent.right
            anchors.margins: 14
            anchors.top: parent.top
            icon: "close"
            hint: Lang.tr("Close")
            onClicked: root.close()
        }

        Loader {
            id: stage
            property real slide: 0
            anchors.left: rail.right
            anchors.right: parent.right
            y: banner.height + slide
            height: parent.height - banner.height
            active: Config.ready && Settings.ready
            sourceComponent: root.pages[root.shown].content ?? foreignPage
        }
    }
}
