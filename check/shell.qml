import QtQuick
import Quickshell

ShellRoot {
    Component.onCompleted: {
        const candidate = Qt.createComponent("CandidateShell.qml", Component.PreferSynchronous);
        console.log(candidate.status === Component.Ready ? "candidate-compiles" : `candidate-fails ${candidate.errorString()}`);
    }
}
