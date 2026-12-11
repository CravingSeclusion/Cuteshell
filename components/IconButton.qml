import QtQuick
import qs.config

// A cloud puff with an icon drawn on it: swells and twinkles on hover, turns pink when active.
Item {
    id: root

    property string icon
    property bool active: false
    property bool sparkle: true
    property int size: Tokens.size.button
    property color color: active ? Tokens.color.candy : mouse.containsMouse ? Tokens.color.petal : "transparent"
    property color iconColor: Tokens.color.text
    property alias hovered: mouse.containsMouse
    property string tooltip

    signal clicked(var mouse)

    implicitWidth: size
    implicitHeight: size

    Behavior on scale {
        Anim { duration: Tokens.anim.fast + 80 }
    }

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: root.color

        Behavior on color {
            ColorAnim { duration: Tokens.anim.fast }
        }
    }

    Icon {
        anchors.centerIn: parent
        name: root.icon
        size: Math.round(root.size * 0.56)
        filled: root.active || mouse.containsMouse
        color: root.iconColor
    }

    Sparkles {
        active: root.sparkle && mouse.containsMouse
    }

    Pressable {
        id: mouse

        hoverScale: 1.08
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        onClicked: m => root.clicked(m)
    }
}
