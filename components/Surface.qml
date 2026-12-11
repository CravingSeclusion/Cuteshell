import QtQuick
import Quickshell.Widgets
import qs.config

// A piece of cloud: a soft rounded body with a lilac outline. `puffy` adds round puffs
// along the edges, drawn outline-first so only the outer edge of the cloud is outlined.
Item {
    id: root

    property color color: Tokens.color.surface
    property color borderColor: Tokens.color.cloudLine
    property real borderWidth: Tokens.border.cloud
    property real radius: Tokens.radius.l
    property bool puffy: false
    property real puffSize: 15
    // the old patch API; clouds have no stitches, shadows or prints
    property color stitchColor
    property bool stitched
    property int stitchInset
    property bool shadow
    property real shadowBlur
    property string pattern
    property real patternOpacity

    default property alias content: inner.data
    readonly property alias body: bg
    property alias overlay: overlayLayer.data

    readonly property real bodyRadius: Math.min(radius, height / 2, width / 2)
    readonly property var puffs: puffy ? edgePuffs(width, height) : []

    // circles centred just inside each edge, with a little seeded size jitter
    function edgePuffs(w: real, h: real): var {
        const out = [];
        const step = puffSize * 2.3;
        const inset = bodyRadius * 0.55;
        const jitter = i => 0.82 + 0.34 * Math.abs(Math.sin(i * 12.9898) * 43758.5453 % 1);
        let k = 0;
        const edge = (len, place) => {
            const n = Math.max(1, Math.round((len - inset * 2) / step));
            for (let i = 0; i <= n; i++) {
                const r = puffSize * jitter(++k);
                place(inset + (len - inset * 2) * i / n, r);
            }
        };
        edge(w, (t, r) => out.push(Qt.vector3d(t, r * 0.4, r)));
        edge(w, (t, r) => out.push(Qt.vector3d(w - t, h - r * 0.4, r)));
        edge(h, (t, r) => out.push(Qt.vector3d(r * 0.4, h - t, r)));
        edge(h, (t, r) => out.push(Qt.vector3d(w - r * 0.4, t, r)));
        return out;
    }

    // model is a count, not the array: puffs are recomputed every frame while the cloud
    // resizes, and an array model would destroy and recreate every circle each time
    Repeater {
        model: root.puffs.length

        Rectangle {
            required property int index
            readonly property vector3d modelData: root.puffs[index] ?? Qt.vector3d(0, 0, 0)
            readonly property real r: modelData.z + root.borderWidth

            x: modelData.x - r
            y: modelData.y - r
            width: r * 2
            height: r * 2
            radius: r
            color: root.borderColor
        }
    }

    Rectangle {
        anchors.fill: parent
        anchors.margins: -root.borderWidth
        radius: root.bodyRadius + root.borderWidth
        color: root.borderColor
    }

    Repeater {
        model: root.puffs.length

        Rectangle {
            required property int index
            readonly property vector3d modelData: root.puffs[index] ?? Qt.vector3d(0, 0, 0)

            x: modelData.x - modelData.z
            y: modelData.y - modelData.z
            width: modelData.z * 2
            height: modelData.z * 2
            radius: modelData.z
            color: root.color
        }
    }

    ClippingRectangle {
        id: bg

        anchors.fill: parent
        radius: root.bodyRadius
        color: root.color

        Behavior on color {
            ColorAnim {}
        }

        Item {
            id: inner

            anchors.fill: parent
        }
    }

    // unclipped layer for stars and bows that sit on the edge
    Item {
        id: overlayLayer

        anchors.fill: parent
        z: 2
    }
}
