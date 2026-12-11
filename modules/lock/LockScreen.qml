import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell
import qs.config
import qs.components
import qs.services
import qs.modules.background

Item {
    id: root

    required property var lock

    Desk {
        id: desk

        anchors.fill: parent
        allowVideo: false
        decorations: false
        visible: false
    }

    MultiEffect {
        anchors.fill: parent
        source: desk
        blurEnabled: true
        blur: 0.8
        blurMax: 48
        saturation: -0.05
    }

    Rectangle {
        anchors.fill: parent
        color: Tokens.color.petal
        opacity: 0.55
    }

    Image {
        anchors.fill: parent
        source: Settings.asset("textures/gingham.png")
        fillMode: Image.Tile
        opacity: 0.12
    }

    // a few things drifting around the edges
    Sticker {
        x: parent.width * 0.08
        y: parent.height * 0.18
        name: "cloud-a"
        size: 170

        SequentialAnimation on y {
            loops: Animation.Infinite
            SoftAnim { to: root.height * 0.15; duration: 6000; easing.type: Easing.InOutSine }
            SoftAnim { to: root.height * 0.18; duration: 6000; easing.type: Easing.InOutSine }
        }
    }

    Sticker {
        x: parent.width * 0.8
        y: parent.height * 0.66
        name: "cloud-stars"
        size: 150

        SequentialAnimation on y {
            loops: Animation.Infinite
            SoftAnim { to: root.height * 0.69; duration: 7000; easing.type: Easing.InOutSine }
            SoftAnim { to: root.height * 0.66; duration: 7000; easing.type: Easing.InOutSine }
        }
    }

    Sticker {
        x: parent.width - width + 20
        y: -20
        name: "sakura-branch"
        size: 240
        tilt: 10
    }

    Sticker {
        x: parent.width * 0.12
        y: parent.height * 0.72
        name: "strawberry"
        size: 64
        tilt: -14
        wobble: true
    }

    ColumnLayout {
        anchors.centerIn: parent
        anchors.verticalCenterOffset: -40
        spacing: Tokens.space.s

        Display {
            Layout.alignment: Qt.AlignHCenter
            text: Time.time
            size: 128
            font.weight: Font.Medium
            color: Tokens.color.rose

            Sparkles {
                active: true
                spots: [Qt.point(-0.06, 0.2), Qt.point(1.04, 0.1), Qt.point(0.98, 0.85)]
            }
        }

        Display {
            Layout.alignment: Qt.AlignHCenter
            text: Qt.formatDate(Time.now, "dddd, d MMMM").toLowerCase()
            size: 26
        }

        Item {
            Layout.preferredHeight: 70
        }

        Surface {
            id: card

            Layout.alignment: Qt.AlignHCenter
            implicitWidth: 420
            implicitHeight: form.implicitHeight + Tokens.space.xl * 2
            radius: Tokens.radius.xl
            pattern: "gingham"
            patternOpacity: 0.12
            transform: Translate {
                id: nudge
            }

            SequentialAnimation {
                id: shake

                loops: 1
                SoftAnim { target: nudge; property: "x"; to: 12; duration: 60 }
                SoftAnim { target: nudge; property: "x"; to: -10; duration: 80 }
                SoftAnim { target: nudge; property: "x"; to: 6; duration: 70 }
                SoftAnim { target: nudge; property: "x"; to: 0; duration: 70 }
            }

            Connections {
                target: root.lock
                function onFailedChanged() {
                    if (root.lock.failed) {
                        shake.restart();
                        field.text = "";
                    }
                }
            }

            ColumnLayout {
                id: form

                anchors.fill: parent
                anchors.margins: Tokens.space.xl
                anchors.topMargin: Tokens.space.xxl + Tokens.space.s
                spacing: Tokens.space.m

                Display {
                    Layout.alignment: Qt.AlignHCenter
                    text: `welcome back, ${Settings.s.userName || Quickshell.env("USER")}`
                    size: Tokens.font.title + 2
                }

                TextBox {
                    id: field

                    Layout.fillWidth: true
                    implicitHeight: 44
                    icon: "lock"
                    secret: true
                    placeholder: "password ♡"
                    onAccepted: root.lock.submit(text)
                    Component.onCompleted: focusInput()
                }

                Label {
                    Layout.alignment: Qt.AlignHCenter
                    visible: text !== ""
                    text: root.lock.status
                    color: root.lock.failed ? Tokens.color.strawberry : Tokens.color.textSoft
                    font.pixelSize: Tokens.font.label
                }
            }

            overlay: [
                Sticker {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: -74
                    name: "bunny-gothic"
                    size: 104
                    wobble: field.text.length > 0
                },
                Sticker {
                    anchors.right: parent.right
                    anchors.rightMargin: -16
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: -14
                    name: "heart.gif"
                    size: 34
                }
            ]
        }
    }

    // media controls along the bottom when something is playing
    Surface {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Tokens.space.xxl
        visible: Media.hasPlayer
        width: mediaRow.implicitWidth + Tokens.space.xl * 2
        height: 52
        radius: Tokens.radius.full

        RowLayout {
            id: mediaRow

            anchors.centerIn: parent
            spacing: Tokens.space.s

            Sticker {
                name: "music-player"
                size: 30
            }

            Label {
                Layout.maximumWidth: 260
                text: Media.artist ? `${Media.title} · ${Media.artist}` : Media.title
            }

            IconButton {
                icon: "skip_previous"
                onClicked: Media.previous()
            }

            IconButton {
                icon: Media.playing ? "pause" : "play_arrow"
                active: true
                onClicked: Media.toggle()
            }

            IconButton {
                icon: "skip_next"
                onClicked: Media.next()
            }
        }
    }
}
