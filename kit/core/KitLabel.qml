import QtQuick
import qs.modules.common.widgets

StyledText {
    property bool caps: false
    textFormat: Text.PlainText
    font.family: Style.family
    font.pixelSize: caps ? Style.noteSize : Style.bodySize
    font.weight: caps ? Font.DemiBold : Font.Normal
    font.letterSpacing: caps ? 0.6 : 0
    font.capitalization: caps ? Font.AllUppercase : Font.MixedCase
    font.features: ({ tnum: 1 })
    color: caps ? Style.muted : Style.text
}
