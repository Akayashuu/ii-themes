//@ pragma UseQApplication
//@ pragma Env QS_NO_RELOAD_POPUP=1
//@ pragma Env QT_QUICK_CONTROLS_STYLE=Basic

import QtQuick
import Quickshell
import qs
import qs.modules.kit.core
import qs.modules.kit.indicators
import qs.modules.kit.overview
import qs.modules.kit.sidebar

ShellRoot {
    FloatingWindow {
        id: window
        implicitWidth: 1500
        implicitHeight: 1000

        KitSidebar {
            id: sidebar
            width: 460
            height: parent.height
        }
        Seeker {
            id: seeker
            x: 480
        }
        Indicator {
            id: indicator
            x: 480
            y: 300
            value: 0.4
            icon: "volume_up"
            name: "Volume"
        }
    }

    Player {
        readonly property var visits: [["grok", "theme", "horizon"], ["tetris", "theme", "capsule"], ["gemini", "theme", "islands"], ["shell", "theme", "strip"], ...Style.forms.map(form => ["grok", form, form])]
        property var sizes: ({})
        window: window

        function section(trait) {
            const item = descendants(sidebar).find(trait);
            const top = item.mapToItem(sidebar, 0, 0).y;
            return { top, bottom: top + item.height };
        }

        function expectForm(theme, look, form) {
            const place = `the panels of ${theme} with the look ${look}`;
            const news = section(item => item.crowned !== undefined);
            const board = section(item => item.crowded !== undefined);
            const [upper, lower] = [news, board].sort((one, other) => one.top - other.top);
            expect(`${place} take the ${form} form`, Style.panelForm === form);
            expect(`the sections stay apart in ${place}`, upper.top >= 0 && upper.bottom <= lower.top && lower.bottom <= sidebar.height);
            expect(`the notifications keep some room in ${place}`, news.bottom - news.top > 100);
            expect(`the search leaves the overview visible in ${place}`, seeker.implicitHeight <= 150 && seeker.implicitWidth <= 1020);
            sizes[form] = `${indicator.implicitWidth}x${indicator.implicitHeight}`;
        }

        steps: [
            () => GlobalStates.sidebarRightOpen = true,
            ...[].concat(...visits.map(([theme, look, form]) => [() => Settings.save({ theme, panelLook: look }), () => {}, () => expectForm(theme, look, form)])),
            () => expect("each form draws its own volume", new Set(Object.values(sizes)).size === Style.forms.length),
            () => Qt.quit()
        ]
    }
}
