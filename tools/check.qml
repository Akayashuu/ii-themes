import QtQuick
import Quickshell
import Quickshell.Io

ShellRoot {
    function report(subject, url) {
        const candidate = Qt.createComponent(url, Component.PreferSynchronous);
        console.log(candidate.status === Component.Ready ? `${subject}-compiles` : `${subject}-fails ${candidate.errorString()}`);
    }

    function reportAll(subject, files) {
        for (const file of new Set(files))
            report(subject, `modules/kit/${file}`);
    }

    function entriesOf(index, key) {
        return Object.entries(JSON.parse(index.text() || "{}")).filter(([, manifest]) => manifest[key]);
    }

    Component.onCompleted: {
        for (const [name, theme] of entriesOf(themes, "entry"))
            report(`theme-${name}`, `modules/kit/themes/${theme.entry}`);
        for (const [name, module] of entriesOf(modules, "plugs"))
            reportAll(`module-${name}`, Object.values(module.plugs));
        for (const [, module] of entriesOf(modules, "dresses"))
            for (const file of Object.values(module.dresses))
                report(`dress-${file}`, `modules/kit/${file}`);
        report("window-settings", "CandidateSettings.qml");
        report("window-welcome", "CandidateWelcome.qml");
        report("candidate", "CandidateShell.qml");
    }

    FileView {
        id: themes
        path: Quickshell.shellPath("modules/kit/themes.json")
        blockLoading: true
        printErrors: false
    }

    FileView {
        id: modules
        path: Quickshell.shellPath("modules/kit/modules.json")
        blockLoading: true
        printErrors: false
    }
}
