import QtQuick

MouseArea {
    id: root
    required property var departure
    required property int place
    readonly property var entry: departure?.choices[place] ?? { icon: "", title: "" }
    readonly property bool chosen: departure?.chosen === place
    readonly property bool lit: chosen || containsMouse
    readonly property bool parting: departure?.leaving && !chosen

    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: departure.leave(place)
    onContainsMouseChanged: {
        if (containsMouse)
            departure.pointed = place;
        else if (departure.pointed === place)
            departure.pointed = -1;
    }
}
