import QtQuick

Field {
    id: root
    property alias options: picker.options
    property alias value: picker.value

    signal picked(var value)

    Picker {
        id: picker
        width: parent.width
        onPicked: value => root.picked(value)
    }
}
