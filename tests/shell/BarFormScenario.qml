//@ pragma UseQApplication
//@ pragma Env QS_NO_RELOAD_POPUP=1
//@ pragma Env QT_QUICK_CONTROLS_STYLE=Basic

import QtQuick
import Quickshell
import qs.modules.common
import qs.modules.kit.bar
import qs.modules.kit.core

ShellRoot {
    FloatingWindow {
        id: window
        implicitWidth: 1500
        implicitHeight: 900

        BarStage {
            id: stage
            width: vertical ? 64 : parent.width
            height: vertical ? parent.height : 40
        }
    }

    Player {
        readonly property var visits: [["theme", "horizon"], ...Style.forms.map(form => [form, form])]
        window: window

        function wear(look, vertical) {
            Config.options.bar.vertical = vertical;
            Settings.save({ theme: "grok", barLook: look });
        }

        function expectForm(form) {
            const place = `the ${stage.vertical ? "vertical" : "horizontal"} bar`;
            const [start, heart, end] = stage.clusters;
            const before = start.from;
            const after = stage.edge - end.to;
            expect(`${place} takes the ${form} form`, stage.form === form);
            expect(`the clusters of ${place} stay apart in the ${form} form`, before >= 0 && start.to < heart.from && heart.to < end.from && after >= 0);
            if (form === "horizon") {
                const hollowed = find(item => item.swirl !== undefined && item.reach !== undefined) !== undefined;
                const inhabited = find(item => item.windows !== undefined && item.drift !== undefined) !== undefined;
                expect(`${place} shows ${stage.vertical ? "the world" : "the black hole"} of its theme`, hollowed === !stage.vertical && inhabited === stage.vertical);
            }
            if (form === "capsule")
                expect(`the capsule is centred in ${place}`, Math.abs(before - after) <= 1);
            else
                expect(`${place} spans the screen in the ${form} form`, Math.max(before, after) <= 24);
        }

        function tour(vertical) {
            return [].concat(...visits.map(([look, form]) => [() => wear(look, vertical), () => {}, () => expectForm(form)]));
        }

        steps: [...tour(false), ...tour(true), () => Qt.quit()]
    }
}
