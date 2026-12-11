import QtQuick
import qs.config

// Material Symbols Rounded glyph; `filled` animates the FILL axis.
Text {
    id: root

    property string name
    property bool filled: false
    property real fill: filled ? 1 : 0
    property int size: Tokens.size.icon

    text: name
    color: Tokens.color.text
    font.family: Tokens.font.symbols
    font.pixelSize: size
    font.variableAxes: ({ "FILL": fill, "wght": 500, "GRAD": 0, "opsz": Math.max(20, Math.min(48, size)) })
    horizontalAlignment: Text.AlignHCenter
    verticalAlignment: Text.AlignVCenter

    Behavior on fill {
        SoftAnim {}
    }
}
