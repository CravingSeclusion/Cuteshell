import QtQuick
import QtQuick.Layouts
import qs.config
import qs.components
import qs.services
import qs.modules.media
import qs.modules.notifications

Popout {
    id: root

    property string page: ""

    name: "control"
    anchors.top: true
    anchors.right: true
    margins.top: Tokens.frame.top - pad + Tokens.space.s
    margins.right: Tokens.frame.right - pad
    originX: 1
    onOpenChanged: if (!open) page = ""

    Surface {
        puffy: true
        id: card

        width: 392
        height: Math.min(main.implicitHeight, 1080 - 120) + Tokens.space.l * 2
        radius: Tokens.radius.xl
        pattern: "gingham"
        patternOpacity: 0.1

        Behavior on height {
            Anim { duration: Tokens.anim.normal }
        }

        // main page and sub pages slide sideways
        Item {
            anchors.fill: parent
            anchors.margins: Tokens.space.l
            clip: true

            ColumnLayout {
                id: main

                width: parent.width
                x: root.page ? -width - Tokens.space.xl : 0
                opacity: root.page ? 0 : 1
                spacing: Tokens.space.m

                Behavior on x {
                    Anim {}
                }
                Behavior on opacity {
                    SoftAnim {}
                }

                Header {
                    Layout.fillWidth: true
                }

                GridLayout {
                    Layout.fillWidth: true
                    columns: 2
                    rowSpacing: Tokens.space.s
                    columnSpacing: Tokens.space.s

                    ToggleTile {
                        Layout.fillWidth: true
                        icon: Net.icon
                        title: "wi-fi"
                        subtitle: Net.label
                        active: Net.connected
                        hasDetails: true
                        onToggled: Net.setWifi(!Net.wifiEnabled)
                        onDetailsRequested: root.page = "wifi"
                    }

                    ToggleTile {
                        Layout.fillWidth: true
                        icon: Bluez.icon
                        title: "bluetooth"
                        subtitle: Bluez.label
                        active: Bluez.enabled
                        hasDetails: true
                        onToggled: Bluez.setEnabled(!Bluez.enabled)
                        onDetailsRequested: root.page = "bluetooth"
                    }

                    ToggleTile {
                        Layout.fillWidth: true
                        icon: Notifs.dnd ? "do_not_disturb_on" : "notifications_active"
                        title: "quiet time"
                        subtitle: Notifs.dnd ? "shh, on" : "off"
                        active: Notifs.dnd
                        onToggled: Notifs.setDnd(!Notifs.dnd)
                    }

                    ToggleTile {
                        Layout.fillWidth: true
                        icon: "local_cafe"
                        title: "stay awake"
                        subtitle: Shell.stayAwake ? "tea time ♡" : "off"
                        active: Shell.stayAwake
                        onToggled: Shell.stayAwake = !Shell.stayAwake
                    }

                    ToggleTile {
                        Layout.fillWidth: true
                        icon: Audio.micMuted ? "mic_off" : "mic"
                        title: "microphone"
                        subtitle: Audio.micMuted ? "muted" : "listening"
                        active: !Audio.micMuted
                        onToggled: Audio.toggleMic()
                    }

                    ToggleTile {
                        Layout.fillWidth: true
                        icon: "photo_camera"
                        title: "snapshot"
                        subtitle: "pick an area"
                        onToggled: Shell.screenshot(false)
                    }

                    ToggleTile {
                        Layout.fillWidth: true
                        Layout.columnSpan: 2
                        icon: Shell.recording ? "stop_circle" : "videocam"
                        title: "record screen"
                        subtitle: Shell.recording ? "recording… tap to stop ♡" : "fullscreen + sound"
                        active: Shell.recording
                        onToggled: Shell.record()
                    }
                }

                Surface {
                    Layout.fillWidth: true
                    implicitHeight: sliders.implicitHeight + Tokens.space.m * 2
                    radius: Tokens.radius.l
                    shadow: false
                    color: Tokens.color.surfaceRaised

                    ColumnLayout {
                        id: sliders

                        anchors.fill: parent
                        anchors.margins: Tokens.space.m
                        spacing: Tokens.space.xs

                        CuteSlider {
                            Layout.fillWidth: true
                            icon: Audio.icon
                            value: Audio.volume
                            muted: Audio.muted
                            onMoved: v => Audio.setVolume(v)
                            onIconClicked: Audio.toggleMute()
                        }

                        CuteSlider {
                            Layout.fillWidth: true
                            visible: Brightness.available
                            icon: "light_mode"
                            value: Brightness.value
                            onMoved: v => Brightness.set(v)
                        }
                    }
                }

                MediaCard {
                    Layout.fillWidth: true
                    visible: Media.hasPlayer
                }

                RowLayout {
                    Layout.fillWidth: true
                    Layout.topMargin: Tokens.space.xs

                    Tag {
                        text: `notes · ${Notifs.list.length}`
                    }

                    Item { Layout.fillWidth: true }

                    Item {
                        visible: Notifs.list.length > 0
                        implicitWidth: clearRow.implicitWidth
                        implicitHeight: 26

                        Behavior on scale {
                            Anim { duration: Tokens.anim.fast + 60 }
                        }

                        RowLayout {
                            id: clearRow

                            anchors.verticalCenter: parent.verticalCenter
                            spacing: Tokens.space.xs

                            Sticker {
                                name: "heart-box"
                                size: 22
                                wobble: clearMouse.containsMouse
                            }

                            Label {
                                text: "clear all"
                                color: Tokens.color.textSoft
                                font.pixelSize: Tokens.font.label
                            }
                        }

                        Pressable {
                            id: clearMouse

                            onClicked: Notifs.clearAll()
                        }
                    }
                }

                ListView {
                    id: notifList

                    Layout.fillWidth: true
                    Layout.preferredHeight: Math.min(contentHeight, 320)
                    visible: count > 0
                    clip: true
                    spacing: Tokens.space.s
                    model: Notifs.list

                    add: Transition {
                        Anim { property: "scale"; from: 0.8; to: 1 }
                        SoftAnim { property: "opacity"; from: 0; to: 1 }
                    }
                    displaced: Transition {
                        Anim { property: "y" }
                    }

                    delegate: NotifCard {
                        required property var modelData

                        width: notifList.width
                        notification: modelData
                        onDismissed: modelData.dismiss()
                    }
                }

                EmptyState {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.bottomMargin: Tokens.space.s
                    visible: Notifs.list.length === 0
                    sticker: "bunny-nap.gif"
                    title: "no notes, all caught up"
                    hint: "enjoy the quiet ♡"
                }
            }

            WifiPage {
                width: parent.width
                x: root.page === "wifi" ? 0 : parent.width + Tokens.space.xl
                visible: x < parent.width
                onBack: root.page = ""

                Behavior on x {
                    Anim {}
                }
            }

            BluetoothPage {
                width: parent.width
                x: root.page === "bluetooth" ? 0 : parent.width + Tokens.space.xl
                visible: x < parent.width
                onBack: root.page = ""

                Behavior on x {
                    Anim {}
                }
            }
        }

        overlay: [
            Sticker {
                anchors.right: parent.right
                anchors.rightMargin: -4
                y: -16
                name: "bow"
                size: 40
                tilt: 18
            },
            Sticker {
                x: -16
                anchors.bottom: parent.bottom
                anchors.bottomMargin: -10
                name: "flowers"
                size: 40
                tilt: -12
            }
        ]
    }
}
