import QtQuick
import Quickshell.Hyprland
import qs

AtlasSpot {
    id: root

    Mount {
        piece: root.realm.casing
        spot: root
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        onContainsMouseChanged: root.realm.hover(root.place, containsMouse)
        onPressed: {
            if (root.atlas.target !== -1)
                return;
            GlobalStates.overviewOpen = false;
            Hyprland.dispatch(`hl.dsp.focus({ workspace = ${root.place} })`);
        }
    }

    DropArea {
        anchors.fill: parent
        onEntered: root.atlas.target = root.place
        onExited: {
            if (root.atlas.target === root.place)
                root.atlas.target = -1;
        }
    }
}
