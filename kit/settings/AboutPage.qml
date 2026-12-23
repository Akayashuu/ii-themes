import QtQuick
import qs.services
import qs.modules.kit.core

Sheet {
    id: root
    readonly property string author: "Akayashuu"
    readonly property string profile: `https://github.com/${author}`
    readonly property string repository: `${profile}/ii-machines`
    readonly property string upstream: "https://github.com/end-4/dots-hyprland"

    Panel {
        Signature {
            name: root.author
        }
        Column {
            width: parent.width
            spacing: 3

            KitLabel {
                width: parent.width
                wrapMode: Text.Wrap
                font.pixelSize: 20
                font.weight: Font.Bold
                color: Style.skin.ink
                text: Lang.tr("Author of ii-machines")
            }
            KitLabel {
                width: parent.width
                wrapMode: Text.Wrap
                color: Style.noteInk
                text: Lang.tr("The kit that dresses this desktop: %1 themes for the bar, the panels, the wallpaper and this window.", Themes.names.length)
            }
        }
        LinkRow {
            links: [
                { icon: "open_in_new", text: "GitHub", url: root.profile },
                { icon: "stacks", text: Lang.tr("Source code"), url: root.repository },
                { icon: "palette", text: Lang.tr("Create a theme"), url: `${root.repository}/blob/main/docs/themes.md` }
            ]
        }
    }

    Origin {
        logo: "illogical-impulse"
        name: "illogical-impulse"
        role: Lang.tr("The original shell, by end-4")
        links: [
            { icon: "open_in_new", text: "GitHub", url: root.upstream },
            { icon: "info", text: Lang.tr("Documentation"), url: "https://end-4.github.io/dots-hyprland-wiki/en/ii-qs/02usage/" },
            { icon: "warning", text: Lang.tr("Issues"), url: `${root.upstream}/issues` },
            { icon: "chat", text: Lang.tr("Discussions"), url: `${root.upstream}/discussions` },
            { icon: "coffee", text: Lang.tr("Donate"), url: "https://github.com/sponsors/end-4" }
        ]
    }

    Origin {
        logo: SystemInfo.logo
        name: SystemInfo.distroName
        role: Lang.tr("The system")
        links: [
            { icon: "open_in_new", text: Lang.tr("Website"), url: SystemInfo.homeUrl },
            { icon: "info", text: Lang.tr("Documentation"), url: SystemInfo.documentationUrl },
            { icon: "chat", text: Lang.tr("Help and support"), url: SystemInfo.supportUrl },
            { icon: "warning", text: Lang.tr("Report a bug"), url: SystemInfo.bugReportUrl },
            { icon: "lock", text: Lang.tr("Privacy policy"), url: SystemInfo.privacyPolicyUrl }
        ]
    }
}
