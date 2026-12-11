import QtQuick
import qs.config

// Dotted seam with a heart in the middle.
Item {
    id: root

    implicitHeight: 12

    Row {
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        spacing: 5

        Repeater {
            model: Math.max(0, Math.floor((root.width + 5) / 8))

            Rectangle {
                required property int index
                readonly property bool middle: index === Math.floor(Math.floor((root.width + 5) / 8) / 2)

                anchors.verticalCenter: parent.verticalCenter
                width: 3
                height: 3
                radius: 1.5
                color: Tokens.color.lilac
                opacity: middle ? 0 : 0.9
            }
        }
    }

    Icon {
        anchors.centerIn: parent
        name: "favorite"
        filled: true
        size: 12
        color: Tokens.color.pink
    }
}
