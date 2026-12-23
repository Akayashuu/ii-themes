pragma Singleton

import QtQuick
import Quickshell

Singleton {
    readonly property string finder: 'PATH="$HOME/.local/bin:$HOME/.cargo/bin:$PATH" exec "$0" "$@"'

    function of(module, usual, argv = []) {
        return ["sh", "-c", finder, Settings.option(module, "binary") || usual, ...argv];
    }
}
