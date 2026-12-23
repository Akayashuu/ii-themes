pragma Singleton

import QtQuick
import Quickshell
import qs
import qs.services
import qs.modules.common

Singleton {
    id: root
    property var last: null
    readonly property bool open: GlobalStates.sidebarLeftOpen
    readonly property string interlocutor: Config.options.policies.ai === 0 ? "" : Ai.models[Ai.currentModelId]?.name ?? ""
    readonly property bool answering: last?.role === "assistant" && !last.done
    readonly property var vitals: ({
        awake: true,
        asleep: false,
        level: Math.min(1, 0.2 + Ai.messageIDs.length / 20),
        agitation: answering ? 1 : 0.2,
        stormy: false
    })

    function listen() {
        last = Ai.messageByID[Ai.messageIDs[Ai.messageIDs.length - 1]] ?? null;
    }

    Connections {
        target: Ai
        function onMessageIDsChanged() {
            Qt.callLater(root.listen);
        }
    }
}
