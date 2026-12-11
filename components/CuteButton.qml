import QtQuick
import QtQuick.Layouts
import qs.config

// Puff-pill button with an optional icon and label.
Surface {
    id: root

    property string icon
    property string text
    property bool primary: false
    property alias hovered: mouse.containsMouse

    signal clicked

    implicitHeight: Tokens.size.button + 4
    implicitWidth: row.implicitWidth + Tokens.space.xl
    radius: Tokens.radius.full
    color: primary ? (mouse.containsMouse ? Tokens.color.bubblegum : Tokens.color.candy) : mouse.containsMouse ? Tokens.color.petal : Tokens.color.surfaceRaised
    borderColor: primary ? Tokens.color.pink : Tokens.color.line
    borderWidth: Tokens.border.width

    Behavior on scale {
        Anim { duration: Tokens.anim.fast + 80 }
    }

    RowLayout {
        id: row

        anchors.centerIn: parent
        spacing: Tokens.space.xs + 2

        Icon {
            visible: root.icon !== ""
            name: root.icon
            filled: mouse.containsMouse
            color: Tokens.color.text
        }

        Label {
            visible: root.text !== ""
            text: root.text
            color: Tokens.color.text
            font.family: Tokens.font.round
            font.weight: Font.Medium
        }
    }

    overlay: Sparkles {
        active: mouse.containsMouse
    }

    Pressable {
        id: mouse

        target: root
        onClicked: root.clicked()
    }
}
