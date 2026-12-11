import QtQuick
import qs.config

Text {
    color: Tokens.color.text
    font.family: Tokens.font.sans
    font.pixelSize: Tokens.font.body
    font.weight: Font.DemiBold
    elide: Text.ElideRight
    verticalAlignment: Text.AlignVCenter
    renderType: Text.NativeRendering
}
