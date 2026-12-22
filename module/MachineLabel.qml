import QtQuick
import qs.modules.common.widgets

StyledText {
    property bool caps: false
    textFormat: Text.PlainText
    font.family: MachineSettings.family
    font.pixelSize: caps ? 11 : 13
    font.weight: caps ? Font.DemiBold : Font.Normal
    font.letterSpacing: caps ? 0.6 : 0
    font.capitalization: caps ? Font.AllUppercase : Font.MixedCase
    font.features: ({ tnum: 1 })
    color: caps ? MachineSettings.muted : MachineSettings.text
}
