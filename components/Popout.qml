import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.config
import qs.services

// Base for every panel: a layer-shell window whose content pops in with a bounce,
// closes on outside click or Escape, and only exists on screen while needed.
PanelWindow {
    id: root

    required property string name
    property bool open: Shell.panel === name
    property bool keyboard: false
    // where the pop grows from, in fractions of the content
    property real originX: 0.5
    property real originY: 0
    property real progress: open ? 1 : 0
    readonly property int pad: 28 // room for the shadow and peeking stickers
    default property alias content: holder.data
    property alias holder: holder

    signal opened

    color: "transparent"
    visible: open || progress > 0.002
    exclusionMode: ExclusionMode.Ignore
    implicitWidth: holder.implicitWidth + pad * 2
    implicitHeight: holder.implicitHeight + pad * 2

    WlrLayershell.namespace: `cuteshell-${name}`
    WlrLayershell.layer: WlrLayer.Overlay
    // let go of the keyboard during a screenshot, so Escape reaches the area picker
    WlrLayershell.keyboardFocus: open && keyboard && !Shell.shooting ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    // explicit geometry, not `item: holder`: that maps the item mid pop-in (scaled to 0.82) and never
    // updates, so clicks near the edges fell through the mask and the focus grab closed the panel
    mask: Region {
        x: root.pad
        y: root.pad
        width: root.open ? holder.width : 0
        height: root.open ? holder.height : 0
    }

    onOpenChanged: if (open) opened()

    Behavior on progress {
        NumberAnimation {
            duration: root.open ? Tokens.anim.slow : Tokens.anim.fast + 40
            easing.type: root.open ? Tokens.anim.enter : Tokens.anim.exit
            easing.overshoot: 1.3
        }
    }

    HyprlandFocusGrab {
        active: root.open && !Shell.capturing
        windows: [root, ...Shell.grabWindows]
        onCleared: if (!Shell.capturing) Shell.close(root.name)
    }

    Item {
        id: holder

        x: root.pad
        y: root.pad
        implicitWidth: childrenRect.width
        implicitHeight: childrenRect.height
        width: root.width - root.pad * 2
        height: root.height - root.pad * 2
        focus: true
        opacity: Math.min(1, root.progress * 1.6)
        scale: 0.82 + 0.18 * root.progress
        transform: Translate {
            y: (1 - Math.min(1, root.progress)) * (root.originY < 0.5 ? -14 : 14)
        }
        transformOrigin: root.originY < 0.5 ? (root.originX < 0.3 ? Item.TopLeft : root.originX > 0.7 ? Item.TopRight : Item.Top) : (root.originX < 0.3 ? Item.BottomLeft : root.originX > 0.7 ? Item.BottomRight : Item.Bottom)

        Keys.onEscapePressed: Shell.close(root.name)
    }
}
