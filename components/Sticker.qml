import QtQuick
import Quickshell
import qs.config

// A decoration from assets/: "bow" -> stickers/bow.png, "heart.gif" -> gifs/heart.gif.
// Wobbles when its parent asks, and only animates while visible.
Item {
    id: root

    property string name
    property real size: 32
    property real tilt: 0
    property bool wobble: false
    property bool playing: true
    property bool mirror: false
    readonly property bool animated: name.endsWith(".gif")
    readonly property url source: name ? Settings.asset(animated ? `gifs/${name}` : `stickers/${name}.png`) : ""

    implicitWidth: size
    implicitHeight: size
    rotation: tilt + wobbleAngle

    property real wobbleAngle: 0

    SequentialAnimation on wobbleAngle {
        running: root.wobble && root.visible
        loops: Animation.Infinite
        alwaysRunToEnd: true
        SoftAnim { to: 7; duration: 260 }
        SoftAnim { to: -6; duration: 340 }
        SoftAnim { to: 0; duration: 260 }
        PauseAnimation { duration: 600 }
    }

    Loader {
        anchors.fill: parent
        sourceComponent: root.animated ? gif : still
    }

    Component {
        id: still

        Image {
            source: root.source
            fillMode: Image.PreserveAspectFit
            sourceSize.width: root.size * 2
            sourceSize.height: root.size * 2
            smooth: true
            mipmap: true
            asynchronous: true
            mirror: root.mirror
        }
    }

    Component {
        id: gif

        AnimatedImage {
            source: root.source
            fillMode: Image.PreserveAspectFit
            playing: root.playing && root.visible && QsWindow.window?.visible !== false
            smooth: true
            mipmap: true
            asynchronous: true
            mirror: root.mirror
        }
    }
}
