import QtQuick
import QtQuick.Shapes
import qs.config

// A crescent moon opening to the right.
Shape {
    id: root

    property real size: 24
    property color color: Tokens.color.starFill
    property color outline: Tokens.color.starLine
    property real outlineWidth: 2

    width: size
    height: size
    preferredRendererType: Shape.CurveRenderer

    ShapePath {
        fillColor: root.color
        strokeColor: root.outline
        strokeWidth: root.outlineWidth
        joinStyle: ShapePath.RoundJoin
        // outer circle from the top tip round the left side to the bottom tip, then back inside
        startX: root.size * 0.72; startY: root.size * 0.12
        PathArc {
            x: root.size * 0.72; y: root.size * 0.88
            radiusX: root.size * 0.43; radiusY: root.size * 0.43
            useLargeArc: true
            direction: PathArc.Counterclockwise
        }
        PathArc {
            x: root.size * 0.72; y: root.size * 0.12
            radiusX: root.size * 0.34; radiusY: root.size * 0.34
            useLargeArc: false
            direction: PathArc.Clockwise
        }
    }
}
