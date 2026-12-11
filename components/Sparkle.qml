import QtQuick
import QtQuick.Shapes
import qs.config

// A four-point twinkle star.
Shape {
    id: root

    property color color: Tokens.color.twinkle
    property real size: 10

    width: size
    height: size
    preferredRendererType: Shape.CurveRenderer

    ShapePath {
        fillColor: root.color
        strokeColor: Qt.darker(root.color, 1.12)
        strokeWidth: 0.8
        startX: root.size / 2; startY: 0
        PathQuad { x: root.size; y: root.size / 2; controlX: root.size * 0.56; controlY: root.size * 0.44 }
        PathQuad { x: root.size / 2; y: root.size; controlX: root.size * 0.56; controlY: root.size * 0.56 }
        PathQuad { x: 0; y: root.size / 2; controlX: root.size * 0.44; controlY: root.size * 0.56 }
        PathQuad { x: root.size / 2; y: 0; controlX: root.size * 0.44; controlY: root.size * 0.44 }
    }
}
