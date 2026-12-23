import QtQuick
import qs.modules.kit.core
import qs.modules.kit.themes.pandemonium

Pandemonium {
    id: theme
    card: "#040b08"
    accent: "#3ecf8e"
    text: "#e6fff3"
    alert: "#ff4d4d"

    possessed: true
    blaze: ["#030a08", "#0a2a1e", "#14614a", "#3ecf8e", "#9af7cb", "#f0fff8"]
    vacancy: Lang.tr("PAUSED")
    walkerInks: ({ "s": "#336791", "d": "#1f4566", "k": "#0c1f30", "o": blaze[5], "t": "#f4efe0", "c": blaze[3] })
    flyerInks: ({ "h": blaze[4], "w": blaze[2], "l": blaze[3], "d": "#249361", "o": blaze[5], "t": blaze[2] })
    guise: ({ "h": blaze[4], "s": blaze[3], "d": "#1f8a5b", "e": blaze[5], "m": blaze[0] })

    walkerFrames: [
        [
            "........ssss..",
            "..sssssdssssss",
            ".ssssssddssoss",
            "sssssssdddssss",
            "sssssssdddssss",
            "s.ssssssdd.tss",
            "s.ssssssss.tts",
            "..ccc..ccc...s",
            "..sss..sss..ss",
            "..dd....dd...."
        ],
        [
            "..............",
            "..sssss.ssss..",
            ".ssssssdssssss",
            "sssssssddssoss",
            "sssssssdddssss",
            "s.sssssdddsss.",
            ".ssssssssd.tss",
            "...ccccccc.tts",
            "...ssssss....s",
            "....ddddd...s."
        ]
    ]
    flyerFrames: [
        [
            "w..h..l..h..w",
            "ww.hhll.hh.ww",
            ".ww.lll...ww.",
            ".wwlllldddww.",
            "..wolldoddw..",
            "...llldddd...",
            ".....dddd....",
            ".....ddd...t.",
            ".....dd..tt..",
            ".....d.tt...."
        ],
        [
            "...h..l..h...",
            "...hhll.hh...",
            "....lll......",
            "...lllldddw..",
            ".wwolldoddww.",
            "wwwllldddd.ww",
            "w....dddd...w",
            ".....ddd.....",
            ".....dd..tt..",
            ".....d.tt..t."
        ]
    ]
    visage: [
        "h......s......h",
        "hh....ss.....hh",
        ".hh..sss....hh.",
        ".hhhssss...hhh.",
        "..hhssssddhhh..",
        "..ssssssdddddd.",
        ".seessssdddeed.",
        ".ssseessdeeddd.",
        ".ssssssmddddd..",
        "...mmmmmmmdd...",
        ".......dddd....",
        ".......ddd.....",
        ".......dd......"
    ]

    skin: Skin {
        frame: [theme.blaze[5], theme.blaze[4], theme.blaze[3], theme.blaze[2]]
        plate: "#e6040b08"
        edge: "#1b5a43"
        ink: "#e6fff3"
        dim: "#8fbfa8"
        glow: "#3ecf8e"
        sky: "#f0fff8"
        skyDim: "#a9e6c9"
        skyShade: "#e6030a08"
        dusk: "#b3030a08"
        words: ({
            locked: Lang.tr("Row level security"),
            gallery: Lang.tr("Infernal schemas"),
            assistant: Lang.tr("Edge demon"),
            session: Lang.tr("Pause the project"),
            polkit: Lang.tr("Service role key"),
            music: Lang.tr("Realtime screams"),
            day: Lang.tr("Eternal cron"),
            tasks: Lang.tr("Pending migrations"),
            promethee: Lang.tr("Stolen fire"),
            level: Lang.tr("Tier"),
            apps: Lang.tr("Tempting tables"),
            crypto: Lang.tr("Infernal billing"),
            coins: Lang.tr("Usage beyond quota"),
            portfolio: Lang.tr("Souls stored")
        })
    }
    prompt: TerminalPrompt {
        edge: "flames"
        linked: true
        glyph: "♆"
        trouble: "☠"
        inks: [theme.blaze[3], theme.blaze[4]]
    }
}
