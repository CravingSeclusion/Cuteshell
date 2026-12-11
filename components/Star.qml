import QtQuick
import QtQuick.Shapes
import qs.config

// A chubby five-point star.
Shape {
    id: root

    property real size: 40
    property color color: Tokens.color.starFill
    property color outline: Tokens.color.starLine
    property real outlineWidth: 2.5

    width: size
    height: size
    preferredRendererType: Shape.CurveRenderer

    ShapePath {
        fillColor: root.color
        strokeColor: root.outline
        strokeWidth: root.outlineWidth
        joinStyle: ShapePath.RoundJoin

        PathPolyline {
            path: {
                const pts = [];
                const c = root.size / 2;
                const outer = root.size * 0.42;
                for (let i = 0; i <= 10; i++) {
                    const a = -Math.PI / 2 + i * Math.PI / 5;
                    const r = i % 2 ? outer * 0.5 : outer;
                    pts.push(Qt.point(c + r * Math.cos(a), c + 0.04 * root.size + r * Math.sin(a)));
                }
                return pts;
            }
        }
    }
}
