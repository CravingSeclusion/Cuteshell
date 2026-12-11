import QtQuick
import qs.config
import qs.components
import qs.services

// A rounded pill battery with the percentage written inside.
Item {
    implicitWidth: 42
    implicitHeight: 20

    Rectangle {
        id: body

        width: parent.width - 4
        height: parent.height
        radius: height / 2
        color: Tokens.color.cream
        border.width: 2
        border.color: Power.low ? Tokens.color.strawberry : Tokens.color.text

        Rectangle {
            x: 3
            y: 3
            width: (parent.width - 6) * Power.percent
            height: parent.height - 6
            radius: height / 2
            color: Power.charging ? Tokens.color.mint : Power.low ? Tokens.color.strawberry : Tokens.color.candy
        }

        Text {
            anchors.centerIn: parent
            text: Math.round(Power.percent * 100)
            color: Tokens.color.text
            font.family: Tokens.font.round
            font.pixelSize: 11
            font.weight: Font.DemiBold
        }
    }

    Rectangle {
        anchors.left: body.right
        anchors.leftMargin: 1
        anchors.verticalCenter: body.verticalCenter
        width: 3
        height: 8
        radius: 1.5
        color: Power.low ? Tokens.color.strawberry : Tokens.color.text
    }
}
