import QtQuick
import QtQuick.Shapes
import qs.config

Shape {
    id: root

    property real size: 22
    property color color: Tokens.color.heart
    property color outline: Tokens.color.heartLine
    property real outlineWidth: 1.6

    width: size
    height: size
    preferredRendererType: Shape.CurveRenderer

    // the mockup's 24-unit heart, scaled
    ShapePath {
        fillColor: root.color
        strokeColor: root.outlineWidth > 0 ? root.outline : "transparent"
        strokeWidth: root.outlineWidth
        scale: Qt.size(root.size / 24, root.size / 24)
        startX: 12; startY: 7
        PathCubic { control1X: 8; control1Y: 1; control2X: 1; control2Y: 4; x: 3; y: 10 }
        PathCubic { control1X: 5; control1Y: 15; control2X: 12; control2Y: 20; x: 12; y: 20 }
        PathCubic { control1X: 12; control1Y: 20; control2X: 19; control2Y: 15; x: 21; y: 10 }
        PathCubic { control1X: 23; control1Y: 4; control2X: 16; control2Y: 1; x: 12; y: 7 }
    }
}
