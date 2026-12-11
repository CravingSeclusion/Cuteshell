import QtQuick
import QtQuick.Shapes
import qs.config

// A ribbon bow with two tails; `size` is the width of its loops.
Shape {
    id: root

    property real size: 60
    readonly property real k: size / 80

    width: size
    height: size * 0.75
    preferredRendererType: Shape.CurveRenderer

    // drawn around (40, 22) on an 80-unit grid
    ShapePath {
        fillColor: Tokens.color.heart
        strokeColor: Tokens.color.heartLine
        strokeWidth: 2
        scale: Qt.size(root.k, root.k)
        startX: 40; startY: 22
        PathCubic { control1X: 10; control1Y: 0; control2X: 2; control2Y: 30; x: 34; y: 28 }
        PathLine { x: 40; y: 22 }
        PathCubic { control1X: 70; control1Y: 0; control2X: 78; control2Y: 30; x: 46; y: 28 }
        PathLine { x: 40; y: 22 }
    }

    ShapePath {
        fillColor: "transparent"
        strokeColor: Tokens.color.heartLine
        strokeWidth: 3
        capStyle: ShapePath.RoundCap
        scale: Qt.size(root.k, root.k)
        startX: 37; startY: 26
        PathLine { x: 26; y: 56 }
        PathMove { x: 43; y: 26 }
        PathLine { x: 56; y: 52 }
    }

    Rectangle {
        x: 35 * root.k
        y: 19 * root.k
        width: 10 * root.k
        height: width
        radius: width / 2
        color: Tokens.color.pink
    }
}
