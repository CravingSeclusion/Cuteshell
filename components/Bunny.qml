import QtQuick
import QtQuick.Shapes
import qs.config

// The mascot: a round bunny head with blushing cheeks.
Item {
    id: root

    property real unit: 1

    implicitWidth: 58 * unit
    implicitHeight: 50 * unit

    component Blob: Rectangle {
        property real cx
        property real cy
        property real rx
        property real ry
        property bool outlined: true

        x: (cx - rx) * root.unit
        y: (cy - ry) * root.unit
        width: rx * 2 * root.unit
        height: ry * 2 * root.unit
        radius: Math.min(width, height) / 2
        color: Tokens.color.cream
        border.width: outlined ? 3 * root.unit : 0
        border.color: Tokens.color.cloudLine
    }

    Blob { cx: 18; cy: 12; rx: 7; ry: 11; rotation: -8 }
    Blob { cx: 40; cy: 12; rx: 7; ry: 11; rotation: 8 }
    Blob { cx: 18; cy: 13; rx: 3; ry: 7; rotation: -8; outlined: false; color: Tokens.color.candy }
    Blob { cx: 40; cy: 13; rx: 3; ry: 7; rotation: 8; outlined: false; color: Tokens.color.candy }
    Blob { cx: 29; cy: 31; rx: 24; ry: 17 }
    Blob { cx: 21; cy: 30; rx: 2.4; ry: 2.4; outlined: false; color: Tokens.color.text }
    Blob { cx: 37; cy: 30; rx: 2.4; ry: 2.4; outlined: false; color: Tokens.color.text }
    Blob { cx: 14; cy: 36; rx: 4; ry: 2.5; outlined: false; color: Tokens.color.heart }
    Blob { cx: 44; cy: 36; rx: 4; ry: 2.5; outlined: false; color: Tokens.color.heart }

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            fillColor: "transparent"
            strokeColor: Tokens.color.text
            strokeWidth: 2 * root.unit
            capStyle: ShapePath.RoundCap
            scale: Qt.size(root.unit, root.unit)
            startX: 26; startY: 35
            PathQuad { x: 32; y: 35; controlX: 29; controlY: 38 }
        }
    }
}
