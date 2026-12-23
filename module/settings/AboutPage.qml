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
                text: "Auteur d'ii-machines"
            }
            KitLabel {
                width: parent.width
                wrapMode: Text.Wrap
                color: Style.noteInk
                text: `Le kit qui habille ce bureau : ${Style.names.length} thèmes pour la barre, les panneaux, le fond d'écran et cette fenêtre.`
            }
        }
        LinkRow {
            links: [
                { icon: "open_in_new", text: "GitHub", url: root.profile },
                { icon: "stacks", text: "Code du kit", url: root.repository },
                { icon: "palette", text: "Créer un thème", url: `${root.repository}#ajouter-un-thème` }
            ]
        }
    }

    Origin {
        logo: "illogical-impulse"
        name: "illogical-impulse"
        role: "Le shell d'origine, par end-4"
        links: [
            { icon: "open_in_new", text: "GitHub", url: root.upstream },
            { icon: "info", text: "Documentation", url: "https://end-4.github.io/dots-hyprland-wiki/en/ii-qs/02usage/" },
            { icon: "warning", text: "Problèmes", url: `${root.upstream}/issues` },
            { icon: "chat", text: "Discussions", url: `${root.upstream}/discussions` },
            { icon: "coffee", text: "Faire un don", url: "https://github.com/sponsors/end-4" }
        ]
    }

    Origin {
        logo: SystemInfo.logo
        name: SystemInfo.distroName
        role: "Le système"
        links: [
            { icon: "open_in_new", text: "Site", url: SystemInfo.homeUrl },
            { icon: "info", text: "Documentation", url: SystemInfo.documentationUrl },
            { icon: "chat", text: "Aide et support", url: SystemInfo.supportUrl },
            { icon: "warning", text: "Signaler un bug", url: SystemInfo.bugReportUrl },
            { icon: "lock", text: "Confidentialité", url: SystemInfo.privacyPolicyUrl }
        ]
    }
}
