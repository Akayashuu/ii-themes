import QtQuick

Log {
    property string host
    property int beat
    text: `${host} login: ${beat % 12 < 7 ? "_" : ""}`
}
