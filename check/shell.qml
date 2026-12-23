import QtQuick
import Quickshell

ShellRoot {
    function report(subject, url) {
        const candidate = Qt.createComponent(url, Component.PreferSynchronous);
        console.log(candidate.status === Component.Ready ? `${subject}-compiles` : `${subject}-fails ${candidate.errorString()}`);
    }

    Component.onCompleted: {
        for (const theme of Quickshell.env("CHECKED_THEMES").split(" ").filter(name => name))
            report(`theme-${theme}`, `modules/kit/themes/${theme}.qml`);
        for (const entry of ["settings", "welcome"])
            report(`entry-${entry}`, `${entry}.qml`);
        report("candidate", "CandidateShell.qml");
    }
}
