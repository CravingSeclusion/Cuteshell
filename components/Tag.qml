import QtQuick
import qs.config

// A small pink puff used as a section label.
Item {
    id: root

    property string text
    property color color: Tokens.color.candy
    property color textColor: Tokens.color.text

    implicitWidth: label.implicitWidth + 16
    implicitHeight: 20

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: root.color
    }

    Label {
        id: label

        anchors.centerIn: parent
        text: root.text.toLowerCase()
        color: root.textColor
        font.pixelSize: Tokens.font.caption
        font.family: Tokens.font.round
        font.weight: Font.Medium
        font.letterSpacing: 0.4
    }
}
