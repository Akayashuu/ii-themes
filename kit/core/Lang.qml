pragma Singleton

import QtQuick
import Quickshell
import qs.modules.common
import qs.services

Singleton {
    id: root
    readonly property string code: Translation.languageCode || "en_US"
    readonly property string family: code.split(/[_-]/)[0]
    readonly property var locale: Qt.locale(code)
    readonly property var layers: [personalRegion.entries, personalFamily.entries, region.entries, common.entries]

    readonly property var pluralRules: ({
        single: () => 0,
        zeroIsSingular: count => count < 2 ? 0 : 1,
        slavic: count => {
            const unit = count % 10;
            const teen = count % 100 > 10 && count % 100 < 20;
            if (unit === 1 && !teen)
                return 0;
            return unit > 1 && unit < 5 && !teen ? 1 : 2;
        },
        usual: count => count === 1 ? 0 : 1
    })
    readonly property var ruleOfFamily: ({
        fr: "zeroIsSingular",
        pt: "zeroIsSingular",
        ru: "slavic",
        uk: "slavic",
        ja: "single",
        zh: "single",
        ko: "single",
        vi: "single",
        id: "single",
        tr: "single"
    })

    function entryOf(sentence) {
        return layers.find(layer => layer[sentence])?.[sentence];
    }

    function fill(sentence, values) {
        return sentence.replace(/%(\d)/g, (place, rank) => values[rank - 1] ?? place);
    }

    function tr(sentence, ...values) {
        const entry = entryOf(sentence);
        const translated = typeof entry === "string" ? entry : Translation.tr(sentence);
        return fill(translated, values);
    }

    function many(count, singular, plural, ...values) {
        const entry = entryOf(plural);
        const translated = Array.isArray(entry);
        const forms = translated ? entry : [singular, plural];
        const rule = pluralRules[translated ? ruleOfFamily[family] ?? "usual" : "usual"];
        return fill(forms[Math.min(rule(count), forms.length - 1)], [count, ...values]);
    }

    function percent(value) {
        return tr("%1%", value);
    }

    function duration(minutes) {
        const hours = Math.floor(minutes / 60);
        return hours > 0 ? tr("%1 h %2", hours, String(minutes % 60).padStart(2, "0")) : tr("%1 min", minutes);
    }

    function date(moment, format) {
        return locale.toString(moment, tr(format));
    }

    Catalogue {
        id: common
        folder: Quickshell.shellPath("modules/kit/translations")
        language: root.family
    }

    Catalogue {
        id: region
        folder: common.folder
        language: root.code
    }

    Catalogue {
        id: personalFamily
        folder: `${Settings.folder}/translations`
        language: root.family
    }

    Catalogue {
        id: personalRegion
        folder: personalFamily.folder
        language: root.code
    }
}
