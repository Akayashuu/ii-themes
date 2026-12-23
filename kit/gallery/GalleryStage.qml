import QtQuick
import qs
import qs.services
import qs.modules.kit.controls
import qs.modules.kit.core

MouseArea {
    id: root
    acceptedButtons: Qt.BackButton | Qt.ForwardButton
    focus: true
    onPressed: event => event.button === Qt.BackButton ? Wallpapers.navigateBack() : Wallpapers.navigateForward()
    Keys.onPressed: event => event.accepted = handle(event)
    Component.onDestruction: Wallpapers.searchQuery = ""

    function handle(event) {
        const steps = {
            [Qt.Key_Left]: -1,
            [Qt.Key_Right]: 1,
            [Qt.Key_Up]: -wall.columns,
            [Qt.Key_Down]: wall.columns
        }[event.key];
        if (event.modifiers & Qt.AltModifier)
            return travel(event.key);
        if (event.modifiers & Qt.ControlModifier && event.key === Qt.Key_V)
            return Curator.visitCopied();
        if (event.modifiers & Qt.ControlModifier && event.key === Qt.Key_L)
            trail.type();
        else if (steps !== undefined)
            wall.step(steps);
        else if (event.key === Qt.Key_Escape)
            Curator.close();
        else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter)
            wall.choose();
        else if (event.key === Qt.Key_Slash)
            search.take();
        else if (event.key === Qt.Key_Backspace)
            search.text = search.text.slice(0, -1);
        else if (event.text.length > 0 && event.text >= " ")
            search.text += event.text;
        else
            return false;
        return true;
    }

    function travel(key) {
        if (key === Qt.Key_Up)
            Wallpapers.navigateUp();
        else if (key === Qt.Key_Left)
            Wallpapers.navigateBack();
        else if (key === Qt.Key_Right)
            Wallpapers.navigateForward();
        else
            return false;
        return true;
    }

    Connections {
        target: Wallpapers
        function onChanged() {
            Curator.close();
        }
    }

    Cabin {
        anchors.fill: parent
        anchors.margins: 10
        title: Style.skin.word("gallery", Lang.tr("Pictures"))
        status: Lang.many(Curator.count, "%1 picture", "%1 pictures")
        vitals: Curator.vitals

        desk: [
            Plate {
                width: parent?.width ?? 0
                place: 1

                KitField {
                    id: search
                    width: parent.width
                    height: Style.controlHeight
                    label: Lang.tr("Search a picture")
                    onTextChanged: Wallpapers.searchQuery = text
                    onSubmitted: wall.choose()
                    onAbandoned: root.forceActiveFocus()
                }
            },
            GalleryDesk {
                width: parent?.width ?? 0
            }
        ]

        GalleryTrail {
            id: trail
            width: parent.width
            onFinished: root.forceActiveFocus()
        }
        GalleryWall {
            id: wall
            y: trail.height + 12
            width: parent.width
            height: parent.height - y
        }
        Meter {
            visible: Wallpapers.thumbnailGenerationRunning
            anchors.bottom: parent.bottom
            width: parent.width
            ratio: Wallpapers.thumbnailGenerationProgress
        }
    }
}
