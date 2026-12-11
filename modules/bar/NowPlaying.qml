import QtQuick
import QtQuick.Layouts
import qs.config
import qs.components
import qs.services

// Track title with a heart-knob progress string and plain prev / play / next icons.
RowLayout {
    id: root

    readonly property real progress: Media.length > 0 ? Math.min(1, Media.position / Media.length) : 0

    spacing: 10

    Icon {
        name: "music_note"
        color: Tokens.color.heartLine
        size: 22
    }

    ColumnLayout {
        spacing: 6

        Label {
            Layout.maximumWidth: 170
            text: Media.title
            font.weight: Font.DemiBold

            Pressable {
                hoverScale: 1.03
                onClicked: Shell.toggle("media")
            }
        }

        Item {
            implicitWidth: 120
            implicitHeight: 6

            Rectangle {
                anchors.fill: parent
                radius: 3
                color: Tokens.color.track
            }

            Rectangle {
                width: parent.width * root.progress
                height: parent.height
                radius: 3
                color: Tokens.color.bubblegum

                Behavior on width {
                    SoftAnim {}
                }
            }

            Heart {
                x: parent.width * root.progress - size / 2
                anchors.verticalCenter: parent.verticalCenter
                size: 13
                color: Tokens.color.pink
                outlineWidth: 0
            }

            MouseArea {
                anchors.fill: parent
                anchors.margins: -6
                cursorShape: Qt.PointingHandCursor
                onClicked: m => Media.seek((m.x - 6) / 120)
            }
        }
    }

    Row {
        Layout.leftMargin: 4

        IconButton {
            icon: "skip_previous"
            size: 40
            onClicked: Media.previous()
        }

        IconButton {
            icon: Media.playing ? "pause" : "play_arrow"
            size: 40
            onClicked: Media.toggle()
        }

        IconButton {
            icon: "skip_next"
            size: 40
            onClicked: Media.next()
        }
    }
}
