import QtQuick
import QtQuick.Shapes
import qs.config
import qs.components

// The default wallpaper: a lavender-to-pink night sky with stars, a crescent moon wearing
// a bow, shooting stars, pink cloud clusters and a soft horizon. Laid out on a 1600x900 grid.
Item {
    id: root

    readonly property real sx: width / 1600
    readonly property real sy: height / 900

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0; color: Tokens.color.skyTop }
            GradientStop { position: 0.38; color: Tokens.color.skyHigh }
            GradientStop { position: 0.72; color: Tokens.color.skyLow }
            GradientStop { position: 1; color: Tokens.color.skyBottom }
        }
    }

    // tiny stars, seeded so they stay put
    Repeater {
        model: 90

        Rectangle {
            required property int index
            readonly property real r1: Math.abs(Math.sin(index * 12.9898) * 43758.5453) % 1
            readonly property real r2: Math.abs(Math.sin(index * 78.233) * 12543.123) % 1
            readonly property real r3: Math.abs(Math.sin(index * 39.425) * 24634.633) % 1

            x: (160 + r1 * 1380) * root.sx
            y: (130 + r2 * 400) * root.sy
            width: 2 + Math.round(r3 * 2)
            height: width
            radius: width / 2
            color: "white"
            opacity: 0.55 + r3 * 0.45

            SequentialAnimation on opacity {
                running: index % 5 === 0
                loops: Animation.Infinite
                PauseAnimation { duration: 1500 + index * 37 }
                SoftAnim { to: 0.2; duration: 1200; easing.type: Easing.InOutSine }
                SoftAnim { to: 1; duration: 1200; easing.type: Easing.InOutSine }
            }
        }
    }

    Repeater {
        model: [[300, 200, 18], [520, 170, 14], [980, 190, 16], [1420, 180, 20], [760, 330, 14], [1300, 420, 12], [420, 400, 16], [1060, 470, 12]]

        Sparkle {
            required property var modelData
            required property int index

            x: modelData[0] * root.sx - size / 2
            y: modelData[1] * root.sy - size / 2
            size: modelData[2] * 1.2
            color: Tokens.color.twinkle

            SequentialAnimation on scale {
                loops: Animation.Infinite
                PauseAnimation { duration: 800 + index * 410 }
                SoftAnim { to: 0.6; duration: 900; easing.type: Easing.InOutSine }
                SoftAnim { to: 1; duration: 900; easing.type: Easing.InOutSine }
            }
        }
    }

    Repeater {
        model: [[250, 300, 36], [860, 250, 30], [1500, 330, 34], [640, 440, 26]]

        Star {
            required property var modelData

            x: modelData[0] * root.sx - size / 2
            y: modelData[1] * root.sy - size / 2
            size: modelData[2]
            outline: "#f2c27a"
            outlineWidth: 2
        }
    }

    // shooting stars
    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: Qt.rgba(1, 1, 1, 0.7)
            strokeWidth: 2
            capStyle: ShapePath.RoundCap
            fillColor: "transparent"
            startX: 560 * root.sx; startY: 220 * root.sy
            PathLine { x: 760 * root.sx; y: 150 * root.sy }
            PathMove { x: 1260 * root.sx; y: 150 * root.sy }
            PathLine { x: 1440 * root.sx; y: 95 * root.sy }
        }
    }

    // crescent moon: a pale disc with a sky-coloured disc over it, and a soft glow
    Item {
        x: 1170 * root.sx
        y: 260 * root.sy

        Rectangle {
            x: -92 * root.sy; y: x
            width: 184 * root.sy; height: width
            radius: width / 2
            color: "#fff6d6"
        }

        Rectangle {
            x: (45 - 84) * root.sy
            y: (-32 - 84) * root.sy
            width: 168 * root.sy; height: width
            radius: width / 2
            color: "#c9bdf0"
        }

        Rectangle {
            x: -110 * root.sy; y: x
            width: 220 * root.sy; height: width
            radius: width / 2
            color: "#fff6d6"
            opacity: 0.12
        }

        Bow {
            x: 62 * root.sy - size / 2
            y: 40 * root.sy - size * 0.28
            size: 76 * root.sy
            rotation: -18
        }
    }

    // pink cloud clusters low in the sky
    Repeater {
        model: [[242, 552, 36], [288, 569, 62], [334, 575, 41], [380, 554, 45], [426, 538, 40], [472, 564, 53], [659, 641, 55], [705, 654, 46], [751, 626, 58], [797, 650, 55], [843, 621, 50], [889, 653, 48], [935, 643, 48], [1065, 563, 39], [1111, 568, 56], [1157, 563, 37], [1203, 550, 38], [1249, 551, 50], [422, 688, 39], [468, 699, 55], [514, 681, 39], [560, 678, 54], [606, 687, 53], [652, 684, 47], [862, 737, 36], [908, 702, 42], [954, 737, 48], [1000, 707, 56], [1046, 714, 47], [1092, 736, 47]]

        Rectangle {
            required property var modelData

            x: (modelData[0] - modelData[2]) * root.sx
            y: modelData[1] * root.sy - modelData[2] * root.sx
            width: modelData[2] * 2 * root.sx
            height: width
            radius: width / 2
            color: "#ffe3f0"
            opacity: 0.9
        }
    }

    // horizon and its reflection
    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            fillColor: Qt.rgba(0.85, 0.79, 0.95, 0.7)
            strokeColor: "transparent"
            startX: 120 * root.sx; startY: 760 * root.sy
            PathQuad { x: 800 * root.sx; y: 740 * root.sy; controlX: 400 * root.sx; controlY: 690 * root.sy }
            PathQuad { x: 1600 * root.sx; y: 720 * root.sy; controlX: 1200 * root.sx; controlY: 790 * root.sy }
            PathLine { x: 1600 * root.sx; y: 900 * root.sy }
            PathLine { x: 0; y: 900 * root.sy }
            PathLine { x: 120 * root.sx; y: 760 * root.sy }
        }

        ShapePath {
            fillColor: "transparent"
            strokeColor: Qt.rgba(1, 1, 1, 0.5)
            strokeWidth: 3
            capStyle: ShapePath.RoundCap
            startX: 300 * root.sx; startY: 770 * root.sy
            PathQuad { x: 1300 * root.sx; y: 775 * root.sy; controlX: 800 * root.sx; controlY: 735 * root.sy }
        }
    }
}
