pragma Singleton

import QtQuick
import Quickshell
import qs.modules.kit.core

Singleton {
    id: root
    readonly property var values: Settings.values
    readonly property var labels: ({ ascii: "ASCII", city: "Ville", dvd: "DVD", gpt: "GPT", japan: "Japon", noel: "Noël", promethee: "Prométhée", rainbow: "Arc-en-ciel", shell: "Sobre", singularity: "Singularité", space: "Espace" })
    readonly property var families: ({
        "IA": ["claude", "deepseek", "gemini", "gpt", "grok", "llama", "mistral", "singularity"],
        "Espace": ["gemini", "grok", "rainbow", "singularity", "space"],
        "Paysages": ["bretagne", "campfire", "chaaaaa", "city", "claude", "france", "japan", "llama", "mistral", "noel", "promethee"],
        "Jeux": ["invaders", "pong", "snake", "tetris"],
        "Rétro": ["ascii", "dvd", "matrix", "shell", "tux"]
    })
    readonly property var strangers: Style.names.filter(name => !Object.values(families).some(family => family.includes(name)))
    readonly property var drawn: values.random.themes
    readonly property bool wholeDraw: drawn.length === 0
    readonly property string scope: wholeDraw ? "tous les thèmes" : drawn.length === 1 ? "un seul thème" : `${drawn.length} thèmes`

    function labelOf(name) {
        return name === "" ? "" : labels[name] ?? name[0].toUpperCase() + name.slice(1);
    }

    function familyOf(key) {
        return key === "" ? Style.names : key === "Perso" ? strangers : Style.names.filter(name => families[key].includes(name));
    }

    function step(way) {
        const names = Style.names;
        Settings.save({ theme: names[(names.indexOf(Style.name) + way + names.length) % names.length] });
    }

    function shuffle(on) {
        Settings.save({ theme: on ? "random" : Style.name });
    }

    function toggleDraw(name) {
        const pool = wholeDraw ? Style.names : drawn;
        const next = pool.includes(name) ? pool.filter(other => other !== name) : [...pool, name];
        if (next.length > 0)
            Settings.save({ random: { themes: next.length === Style.names.length ? [] : next } });
    }
}
