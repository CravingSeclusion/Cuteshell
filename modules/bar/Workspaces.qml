import QtQuick
import QtQuick.Shapes
import Quickshell.Hyprland
import qs.config
import qs.components
import qs.services

// Numbered stars hanging from a dotted garland under the clock. The active one is yellow and bobs.
Item {
    id: root

    readonly property int count: Math.max(5, ...Hyprland.workspaces.values.filter(w => w.id > 0).map(w => w.id))
    readonly property real span: 204 + Math.max(0, count - 5) * 48

    implicitWidth: span + 76
    implicitHeight: 170

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            fillColor: "transparent"
            strokeColor: Tokens.color.mauve
            strokeWidth: Tokens.border.stitchWidth
            strokeStyle: ShapePath.DashLine
            dashPattern: [Tokens.border.dash, Tokens.border.gap]
            capStyle: ShapePath.RoundCap
            startX: 0; startY: 74
            PathQuad { x: root.width; y: 74; controlX: root.width / 2; controlY: 150 }
        }
    }

    Repeater {
        model: root.count

        Item {
            id: star

            required property int index
            readonly property int wsId: index + 1
            readonly property bool active: Hypr.activeWs === wsId
            readonly property bool occupied: Hypr.occupied(wsId)
            readonly property real t: root.count > 1 ? index / (root.count - 1) : 0.5
            property real bob: 0

            x: 38 + root.span * t - width / 2
            y: 110 + 32 * Math.sin(Math.PI * t) - height / 2 + bob
            width: 44
            height: 44

            Behavior on scale {
                Anim { duration: Tokens.anim.fast + 80 }
            }

            SequentialAnimation on bob {
                running: star.active
                loops: Animation.Infinite
                alwaysRunToEnd: true
                SoftAnim { to: -4; duration: 900; easing.type: Easing.InOutSine }
                SoftAnim { to: 0; duration: 900; easing.type: Easing.InOutSine }
            }

            Star {
                anchors.centerIn: parent
                size: 40
                color: star.active ? Tokens.color.butter : star.occupied ? Tokens.color.petal : Tokens.color.cream
                outline: star.active ? Tokens.color.starLine : Tokens.color.mauve
            }

            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 2
                text: star.wsId
                color: Tokens.color.text
                font.family: Tokens.font.round
                font.pixelSize: 12
                font.weight: Font.Bold
            }

            Sparkles {
                active: mouse.containsMouse
            }

            Pressable {
                id: mouse

                hoverScale: 1.12
                onClicked: Hypr.focusWorkspace(star.wsId)
                onWheel: w => Hypr.cycleWorkspace(w.angleDelta.y < 0)
            }
        }
    }
}
