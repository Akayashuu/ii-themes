import QtQuick
import Quickshell.Io

QtObject {
    id: root
    required property string folder
    required property string language
    property var entries: ({})

    readonly property FileView file: FileView {
        path: `${root.folder}/${root.language}.json`
        blockLoading: true
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.entries = root.parse(text())
        onLoadFailed: root.entries = {}
    }

    function parse(text) {
        try {
            return JSON.parse(text);
        } catch (error) {
            console.warn(`[ii-machines] translations ignored in ${file.path}:`, error);
            return {};
        }
    }
}
