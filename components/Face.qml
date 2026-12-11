import QtQuick
import qs.config

// Two eyes and a blush. `mood`: "calm", "happy" (^ ^), "sleepy" (- -), "wow" (o o).
Item {
    id: root

    property string mood: "calm"
    property color color: Tokens.color.text
    property real unit: 3 // eye size
    property bool blush: true

    implicitWidth: unit * 7
    implicitHeight: unit * 3

    Repeater {
        model: 2

        Item {
            required property int index

            x: index ? root.width - root.unit * 1.6 : root.unit * 0.6
            y: 0
            width: root.unit
            height: root.unit * 1.4

            Rectangle {
                id: eye

                anchors.centerIn: parent
                visible: root.mood === "calm" || root.mood === "wow"
                width: root.mood === "wow" ? root.unit * 1.3 : root.unit
                height: blink.closed ? root.unit * 0.25 : width * (root.mood === "wow" ? 1 : 1.25)
                radius: width / 2
                color: root.color

                Behavior on height {
                    SoftAnim { duration: 80 }
                }
            }

            Text {
                anchors.centerIn: parent
                visible: !eye.visible
                text: root.mood === "happy" ? "^" : "–"
                color: root.color
                font.pixelSize: root.unit * 3.4
                font.weight: Font.Black
                font.family: Tokens.font.sans
            }
        }
    }

    Repeater {
        model: root.blush ? 2 : 0

        Rectangle {
            required property int index

            x: index ? root.width - width + root.unit * 0.6 : -root.unit * 0.6
            y: root.unit * 1.7
            width: root.unit * 1.9
            height: root.unit
            radius: height / 2
            color: Tokens.color.pink
            opacity: 0.7
        }
    }

    Timer {
        id: blink

        property bool closed: false

        interval: closed ? 120 : 2800 + Math.random() * 2600
        running: root.visible && root.mood === "calm"
        repeat: true
        onTriggered: closed = !closed
    }
}
