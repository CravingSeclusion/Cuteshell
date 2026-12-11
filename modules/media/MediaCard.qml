import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import qs.config
import qs.components
import qs.services

// Now playing: cover in a scalloped frame, serif title, a seek seam and candy controls.
Surface {
    puffy: true
    id: root

    implicitHeight: col.implicitHeight + Tokens.space.l * 2
    radius: Tokens.radius.xl
    pattern: "dots"
    patternOpacity: 0.14
    color: Tokens.color.petal

    ColumnLayout {
        id: col

        anchors.fill: parent
        anchors.margins: Tokens.space.l
        spacing: Tokens.space.m
        visible: Media.hasPlayer

        RowLayout {
            Layout.fillWidth: true
            spacing: Tokens.space.m

            Item {
                Layout.preferredWidth: 76
                Layout.preferredHeight: 76

                ClippingRectangle {
                    anchors.fill: parent
                    radius: Tokens.radius.l
                    color: Tokens.color.blush
                    border.width: 2
                    border.color: Tokens.color.surfaceRaised

                    Image {
                        anchors.fill: parent
                        source: Media.art
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        visible: status === Image.Ready
                        sourceSize.width: 160
                        sourceSize.height: 160
                    }

                    Sticker {
                        anchors.centerIn: parent
                        visible: !Media.art
                        name: "music-player"
                        size: 50
                    }
                }

                // spins slowly while music plays
                Sticker {
                    x: parent.width - 16
                    y: -10
                    name: "heart.gif"
                    size: 24
                    playing: Media.playing
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: Tokens.space.xxs

                Tag {
                    text: Media.player?.identity || "music"
                }

                Display {
                    Layout.fillWidth: true
                    text: Media.title
                    size: Tokens.font.title + 2
                    font.weight: Font.DemiBold
                }

                Label {
                    Layout.fillWidth: true
                    text: Media.artist
                    color: Tokens.color.textSoft
                    font.pixelSize: Tokens.font.label
                }
            }
        }

        // seek seam
        Item {
            Layout.fillWidth: true
            implicitHeight: 14

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width
                height: 6
                radius: 3
                color: Tokens.color.blush
                border.width: 1
                border.color: Tokens.color.line

                Rectangle {
                    width: Media.length > 0 ? parent.width * Math.min(1, Media.position / Media.length) : 0
                    height: parent.height
                    radius: 3
                    color: Tokens.color.pink

                    Behavior on width {
                        SoftAnim { duration: 900; easing.type: Easing.Linear }
                    }
                }
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Media.player?.canSeek ? Qt.PointingHandCursor : Qt.ArrowCursor
                onClicked: m => Media.seek(m.x / width)
            }
        }

        RowLayout {
            Layout.fillWidth: true

            Label {
                text: fmt(Media.position)
                color: Tokens.color.textFaint
                font.pixelSize: Tokens.font.caption

                function fmt(s: real): string {
                    const t = Math.max(0, Math.floor(s));
                    return `${Math.floor(t / 60)}:${String(t % 60).padStart(2, "0")}`;
                }
            }

            Item { Layout.fillWidth: true }

            IconButton {
                icon: "skip_previous"
                onClicked: Media.previous()
            }

            IconButton {
                icon: Media.playing ? "pause" : "play_arrow"
                size: 42
                active: true
                onClicked: Media.toggle()
            }

            IconButton {
                icon: "skip_next"
                onClicked: Media.next()
            }

            Item { Layout.fillWidth: true }

            IconButton {
                visible: Media.players.length > 1
                icon: "swap_horiz"
                size: 26
                onClicked: Media.cycle()
            }
        }
    }

    EmptyState {
        anchors.centerIn: parent
        visible: !Media.hasPlayer
        sticker: "bunny-nap.gif"
        title: "it's quiet in here"
        hint: "play something cute ♡"
    }
}
