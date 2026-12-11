import QtQuick
import qs.config

// Round type for headings, numbers and the clock.
Text {
    property int size: Tokens.font.heading

    color: Tokens.color.text
    font.family: Tokens.font.serif
    font.pixelSize: size
    font.weight: Font.DemiBold
    elide: Text.ElideRight
    verticalAlignment: Text.AlignVCenter
}
