import QtQuick

Item {
    id: root
    required property Component piece
    required property var spot

    anchors.fill: parent

    Component.onCompleted: {
        if (!piece)
            return;
        const made = piece.createObject(root, { spot });
        if (made)
            made.anchors.fill = root;
        else
            console.warn("[ii-machines] overview piece ignored:", piece.errorString());
    }
}
