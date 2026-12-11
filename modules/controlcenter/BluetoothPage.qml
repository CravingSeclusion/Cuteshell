import QtQuick
import QtQuick.Layouts
import qs.config
import qs.components
import qs.services

ColumnLayout {
    id: root

    signal back

    spacing: Tokens.space.s
    onVisibleChanged: Bluez.setScanning(visible)

    RowLayout {
        Layout.fillWidth: true

        IconButton {
            icon: "arrow_back"
            onClicked: root.back()
        }

        Display {
            Layout.fillWidth: true
            text: "bluetooth"
            size: Tokens.font.title + 2
        }

        Toggle {
            checked: Bluez.enabled
            onToggled: Bluez.setEnabled(!Bluez.enabled)
        }
    }

    ListView {
        Layout.fillWidth: true
        Layout.preferredHeight: Math.min(contentHeight, 340)
        visible: Bluez.enabled && count > 0
        clip: true
        spacing: Tokens.space.xs
        model: Bluez.devices

        delegate: Surface {
            id: row

            required property var modelData

            width: ListView.view.width
            height: 48
            radius: Tokens.radius.m
            shadow: false
            stitched: modelData.connected
            color: modelData.connected ? Tokens.color.candy : hover.containsMouse ? Tokens.color.petal : Tokens.color.surfaceRaised

            MouseArea {
                id: hover

                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: Bluez.activate(row.modelData)
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: Tokens.space.m
                anchors.rightMargin: Tokens.space.m
                spacing: Tokens.space.s

                Icon {
                    name: {
                        const i = row.modelData.icon ?? "";
                        return i.includes("headset") || i.includes("audio") ? "headphones" : i.includes("mouse") ? "mouse" : i.includes("keyboard") ? "keyboard" : i.includes("phone") ? "smartphone" : i.includes("game") ? "sports_esports" : "bluetooth";
                    }
                    filled: row.modelData.connected
                }

                Label {
                    Layout.fillWidth: true
                    text: row.modelData.name
                }

                Label {
                    visible: row.modelData.batteryAvailable
                    text: `${Math.round(row.modelData.battery * 100)}%`
                    color: Tokens.color.textSoft
                    font.pixelSize: Tokens.font.caption
                }

                Label {
                    text: row.modelData.pairing ? "pairing…" : row.modelData.connected ? "connected ♡" : row.modelData.paired ? "paired" : "new"
                    color: row.modelData.connected ? Tokens.color.strawberry : Tokens.color.textFaint
                    font.pixelSize: Tokens.font.caption
                }
            }
        }
    }

    EmptyState {
        Layout.alignment: Qt.AlignHCenter
        Layout.topMargin: Tokens.space.l
        visible: !Bluez.enabled || Bluez.devices.length === 0
        sticker: "bunny-carrots.gif"
        title: !Bluez.available ? "no bluetooth here" : Bluez.enabled ? "searching for friends…" : "bluetooth is off"
    }
}
