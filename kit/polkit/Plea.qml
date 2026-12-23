import QtQuick
import qs.modules.kit.core
import qs.services

Item {
    id: root
    property int typed: 0
    property bool answered: false
    property bool refused: false
    readonly property bool ready: PolkitService.interactionAvailable
    readonly property bool checking: answered && !ready
    readonly property bool masked: !(PolkitService.flow?.responseVisible ?? false)
    readonly property string message: PolkitService.cleanMessage
    readonly property string prompt: PolkitService.cleanPrompt
    readonly property string stateLabel: refused ? Lang.tr("Incorrect password") : checking ? Lang.tr("Checking") : Lang.tr("Waiting for you")
    readonly property var vitals: ({
        awake: true,
        asleep: false,
        level: Math.min(1, typed / 12),
        agitation: checking ? 1 : Math.min(0.7, 0.15 + typed / 20),
        stormy: refused
    })

    signal renewed()

    onReadyChanged: {
        if (!ready)
            return;
        refused = answered;
        answered = false;
        renewed();
    }

    function answer(text) {
        if (!ready)
            return;
        answered = true;
        refused = false;
        PolkitService.submit(text);
    }

    function cancel() {
        PolkitService.cancel();
    }
}
