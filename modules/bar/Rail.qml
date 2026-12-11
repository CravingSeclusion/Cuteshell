import QtQuick
import qs.config
import qs.components
import qs.services

// The left cloud wall: one icon per workspace, numbered with a little badge.
Column {
    id: root

    property var icons: ["home", "star", "sports_esports", "music_note", "local_florist"]

    spacing: 10

    Repeater {
        model: root.icons

        Item {
            id: button

            required property string modelData
            required property int index
            readonly property int wsId: index + 1
            readonly property bool active: Hypr.activeWs === wsId

            width: Tokens.size.puff
            height: Tokens.size.puff

            Behavior on scale {
                Anim { duration: Tokens.anim.fast + 80 }
            }

            Rectangle {
                anchors.fill: parent
                radius: width / 2
                color: button.active ? Tokens.color.candy : mouse.containsMouse ? Tokens.color.petal : "transparent"

                Behavior on color {
                    ColorAnim { duration: Tokens.anim.fast }
                }
            }

            Icon {
                anchors.centerIn: parent
                name: button.modelData
                size: 22
            }

            Rectangle {
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.rightMargin: -3
                anchors.bottomMargin: -2
                width: 19
                height: 19
                radius: width / 2
                color: button.active ? Tokens.color.pink : Tokens.color.badge
                border.width: 2
                border.color: Tokens.color.cream

                Text {
                    anchors.centerIn: parent
                    text: button.wsId
                    color: button.active ? Tokens.color.onAccent : Tokens.color.text
                    font.family: Tokens.font.round
                    font.pixelSize: 10
                    font.weight: Font.Bold
                }
            }

            Sparkles {
                active: mouse.containsMouse
            }

            Pressable {
                id: mouse

                hoverScale: 1.08
                onClicked: Hypr.focusWorkspace(button.wsId)
            }
        }
    }
}
