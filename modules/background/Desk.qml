import QtQuick
import QtMultimedia
import qs.config
import qs.components
import qs.services

// What sits behind everything: an image, a looping video, or (by default) the cloud-dream sky.
Item {
    id: root

    property string source: Settings.s.wallpaper
    property bool allowVideo: true
    property bool decorations: true
    readonly property bool video: /\.(mp4|webm|mkv)$/i.test(source)
    readonly property bool desk: source === "" || (video && !allowVideo)

    Sky {
        anchors.fill: parent
        visible: root.desk
    }

    Image {
        anchors.fill: parent
        visible: !root.desk && !root.video
        source: visible ? (root.source.includes("://") ? root.source : `file://${root.source}`) : ""
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        sourceSize.width: root.width
        sourceSize.height: root.height
    }

    Loader {
        anchors.fill: parent
        active: root.video && root.allowVideo

        sourceComponent: Video {
            source: `file://${root.source}`
            fillMode: VideoOutput.PreserveAspectCrop
            loops: MediaPlayer.Infinite
            muted: true
            autoPlay: true
        }
    }

    Polaroid {
        visible: root.desk && root.decorations && Settings.s.desktopPolaroid
        x: parent.width * 0.12
        y: parent.height * 0.46
    }
}
