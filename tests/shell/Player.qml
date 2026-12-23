import QtQuick
import QtTest
import Quickshell.Io
import qs.modules.kit.core

Item {
    id: root
    required property var window
    required property var steps
    property int step: 0
    property string output: ""
    readonly property bool settled: !shell.running && Object.keys(Settings.pending).length === 0

    function expect(behaviour, holds) {
        console.log(holds ? "scenario-holds" : "scenario-breaks", behaviour);
    }

    function descendants(item) {
        return [item, ...[].concat(...Array.from(item.children, descendants))];
    }

    function find(matches) {
        return descendants(window.contentItem).find(matches);
    }

    function press(text) {
        const button = find(item => item.clicked && (item.text === text || item.hint === text));
        if (button)
            button.clicked(null);
        else
            expect(`the button "${text}" exists`, false);
    }

    function touch(item, across = 0.5) {
        pointer.mouseClick(item, item.width * across, item.height / 2, Qt.LeftButton, Qt.NoModifier, -1);
    }

    function type(character) {
        pointer.keyClickChar(character, Qt.NoModifier, -1);
    }

    function hover(item) {
        pointer.mouseMove(item, item.width / 2, item.height / 2, -1, Qt.NoButton, Qt.NoModifier);
    }

    function run(command) {
        shell.command = ["bash", "-c", `config=$1; ${command}`, "bash", Settings.path];
        shell.running = true;
    }

    function readConfig() {
        run("cat $config");
    }

    function replaceConfig(content) {
        shell.command = ["bash", "-c", `printf %s "$2" >"$1.new" && mv "$1.new" "$1"`, "bash", Settings.path, content];
        shell.running = true;
    }

    function config() {
        try {
            return JSON.parse(output);
        } catch (error) {
            return {};
        }
    }

    TestEvent {
        id: pointer
    }

    Process {
        id: shell
        stdout: StdioCollector {
            onStreamFinished: root.output = text
        }
    }

    Timer {
        interval: 550
        running: root.settled
        repeat: true
        onTriggered: {
            if (root.step < root.steps.length) {
                root.steps[root.step++]();
                return;
            }
            root.expect("closing the window ends the process", false);
            Qt.quit();
        }
    }
}
