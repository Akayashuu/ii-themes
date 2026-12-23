import Quickshell
import Quickshell.Io
import qs

IpcHandler {
    id: root
    property bool wanted: false
    readonly property bool due: wanted && !GlobalStates.screenLocked
    target: "iiThemes"

    function reload(): void {
        Quickshell.reload(true);
    }

    function restart(): void {
        wanted = true;
    }

    onDueChanged: {
        if (due)
            Quickshell.execDetached(["sh", Quickshell.shellPath("modules/kit/core/restart.sh")]);
    }
}
