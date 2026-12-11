import QtQuick
import qs.config

// On/off switch; the knob smiles when it's on.
Item {
    id: root

    property bool checked: false

    signal toggled

    implicitWidth: 44
    implicitHeight: 24

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: root.checked ? Tokens.color.pink : Tokens.color.blush
        border.width: Tokens.border.width
        border.color: root.checked ? Qt.darker(Tokens.color.pink, 1.1) : Tokens.color.line

        Behavior on color {
            ColorAnim { duration: Tokens.anim.fast }
        }
    }

    Rectangle {
        x: root.checked ? root.width - width - 3 : 3
        anchors.verticalCenter: parent.verticalCenter
        width: 18
        height: 18
        radius: 9
        color: Tokens.color.surfaceRaised
        border.width: 1
        border.color: Tokens.color.line

        Behavior on x {
            Anim {}
        }

        Face {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 1
            unit: 1.7
            mood: root.checked ? "happy" : "sleepy"
            blush: root.checked
        }
    }

    Sparkles {
        active: root.checked && mouse.containsMouse
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggled()
    }
}
