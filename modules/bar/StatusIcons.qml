import QtQuick
import qs.config
import qs.components
import qs.services

// Status drawn on the top-right cloud; any of it opens the control centre.
Item {
    id: root

    readonly property bool open: Shell.panel === "control"

    implicitWidth: row.implicitWidth + Tokens.space.m * 2
    implicitHeight: Tokens.size.puff

    Behavior on scale {
        Anim { duration: Tokens.anim.fast + 80 }
    }

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: root.open ? Tokens.color.candy : mouse.containsMouse ? Tokens.color.petal : "transparent"

        Behavior on color {
            ColorAnim { duration: Tokens.anim.fast }
        }
    }

    Row {
        id: row

        anchors.centerIn: parent
        spacing: Tokens.space.m

        Icon {
            anchors.verticalCenter: parent.verticalCenter
            name: Net.icon
            color: Net.connected ? Tokens.color.text : Tokens.color.textFaint
        }

        Icon {
            anchors.verticalCenter: parent.verticalCenter
            visible: Bluez.available
            name: Bluez.icon
            color: Bluez.connected.length ? Tokens.color.text : Tokens.color.textFaint
        }

        Icon {
            anchors.verticalCenter: parent.verticalCenter
            name: Audio.icon
            color: Audio.muted ? Tokens.color.textFaint : Tokens.color.text

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.NoButton
                onWheel: w => Audio.nudge(w.angleDelta.y > 0 ? 0.05 : -0.05)
            }
        }

        Icon {
            anchors.verticalCenter: parent.verticalCenter
            visible: Brightness.available
            name: "light_mode"

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.NoButton
                onWheel: w => Brightness.nudge(w.angleDelta.y > 0 ? 0.05 : -0.05)
            }
        }

        Battery {
            anchors.verticalCenter: parent.verticalCenter
            visible: Power.hasBattery
        }

        Item {
            anchors.verticalCenter: parent.verticalCenter
            implicitWidth: bell.implicitWidth
            implicitHeight: bell.implicitHeight

            Icon {
                id: bell

                name: Notifs.dnd ? "notifications_off" : "notifications"
                color: Notifs.dnd ? Tokens.color.textFaint : Tokens.color.text
            }

            Rectangle {
                visible: Notifs.list.length > 0 && !Notifs.dnd
                x: parent.width - 9
                y: -5
                width: Math.max(16, count.implicitWidth + 6)
                height: 16
                radius: 8
                color: Tokens.color.pink
                border.width: 2
                border.color: Tokens.color.cream

                Text {
                    id: count

                    anchors.centerIn: parent
                    text: Notifs.list.length > 9 ? "9+" : Notifs.list.length
                    color: Tokens.color.onAccent
                    font.family: Tokens.font.round
                    font.pixelSize: 9
                    font.weight: Font.Bold
                }
            }
        }
    }

    Sparkles {
        active: mouse.containsMouse
    }

    Pressable {
        id: mouse

        target: root
        hoverScale: 1.04
        z: -1
        onClicked: Shell.toggle("control")
        onWheel: w => Audio.nudge(w.angleDelta.y > 0 ? 0.05 : -0.05)
    }
}
