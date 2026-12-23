import QtQuick

Loader {
    property string surface: ""
    property bool dressed: Surfaces.themed(surface)
    property bool torn: false
    required property Component themed
    required property Component original

    sourceComponent: dressed && !torn ? themed : original
    onStatusChanged: {
        if (status === Loader.Error)
            torn = true;
    }
}
