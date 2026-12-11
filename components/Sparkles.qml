import QtQuick
import qs.config

// Little stars that pop out around the parent while `active`.
Item {
    id: root

    property bool active: false
    property var colors: [Tokens.color.starFill, Tokens.color.pink, Tokens.color.twinkle]
    // corner positions as fractions of the parent, slightly outside the edges
    property var spots: [Qt.point(-0.08, 0.05), Qt.point(1.0, -0.1), Qt.point(0.92, 0.9), Qt.point(0.04, 0.95)]

    anchors.fill: parent
    z: 5

    Repeater {
        model: root.spots

        Sparkle {
            required property point modelData
            required property int index

            x: modelData.x * root.width - size / 2
            y: modelData.y * root.height - size / 2
            size: 7 + (index % 2) * 4
            color: root.colors[index % root.colors.length]
            scale: root.active ? 1 : 0
            opacity: root.active ? 1 : 0
            rotation: root.active ? 0 : -60

            Behavior on scale {
                Anim { duration: Tokens.anim.normal + index * 70 }
            }
            Behavior on opacity {
                SoftAnim { duration: Tokens.anim.fast }
            }
            Behavior on rotation {
                SoftAnim { duration: Tokens.anim.slow }
            }

            SequentialAnimation on opacity {
                running: root.active
                loops: Animation.Infinite
                PauseAnimation { duration: 500 + index * 230 }
                SoftAnim { to: 0.35; duration: 420 }
                SoftAnim { to: 1; duration: 420 }
            }
        }
    }
}
