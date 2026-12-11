pragma Singleton

import QtQuick
import Quickshell

// Every colour, size and motion value the shell uses lives here.
Singleton {
    readonly property QtObject color: QtObject {
        // cloud
        readonly property color cream: "#fffafd"
        readonly property color petal: "#fdeef6"
        readonly property color blush: "#fbf1f8"
        readonly property color peach: "#f9dbe8"
        readonly property color lilac: "#d9b8de"
        readonly property color mauve: "#c99bd4"
        readonly property color dusk: "#b48fc0"
        readonly property color rose: "#c07aa6"

        // accents
        readonly property color pink: "#ef9fc2"
        readonly property color candy: "#fbd6e7"
        readonly property color bubblegum: "#f2a7c8"
        readonly property color strawberry: "#e0779f"
        readonly property color butter: "#ffe08a"
        readonly property color mint: "#c4e6d4"
        readonly property color sky: "#c4b3ec"

        readonly property color cloudLine: "#e3c6e4"
        readonly property color starFill: "#fff1b8"
        readonly property color starLine: "#e0a54d"
        readonly property color heart: "#f6b3cf"
        readonly property color heartLine: "#d987ad"
        readonly property color twinkle: "#fffbe9"
        readonly property color track: "#f3e1f0"
        readonly property color badge: "#efdcf2"

        readonly property color skyTop: "#a9a6e6"
        readonly property color skyHigh: "#c4b3ec"
        readonly property color skyLow: "#f2c4de"
        readonly property color skyBottom: "#f9dbe8"

        readonly property color text: "#7a4f86"
        readonly property color textSoft: "#9473a0"
        readonly property color textFaint: "#bda3c6"
        readonly property color onAccent: "#ffffff"

        readonly property color surface: cream
        readonly property color surfaceRaised: "#ffffff"
        readonly property color surfaceSunken: petal
        readonly property color line: cloudLine
        readonly property color stitch: lilac
        readonly property color shadow: Qt.rgba(0.48, 0.31, 0.53, 0.14)
        readonly property color scrim: Qt.rgba(0.48, 0.31, 0.53, 0.3)
    }

    // 4px grid
    readonly property QtObject space: QtObject {
        readonly property int xxs: 2
        readonly property int xs: 4
        readonly property int s: 8
        readonly property int m: 12
        readonly property int l: 16
        readonly property int xl: 24
        readonly property int xxl: 32
    }

    readonly property QtObject radius: QtObject {
        readonly property int s: 10
        readonly property int m: 16
        readonly property int l: 24
        readonly property int xl: 32
        readonly property int full: 999
    }

    readonly property QtObject border: QtObject {
        readonly property real width: 2
        readonly property real cloud: 3 // outline around cloud surfaces
        readonly property real frame: 5 // outline around the screen frame
        readonly property real icon: 2.2
        // kept for the few dotted strings left
        readonly property real stitchWidth: 2
        readonly property int stitchInset: 5
        readonly property real dash: 1
        readonly property real gap: 2.5
    }

    readonly property QtObject font: QtObject {
        readonly property string round: "Fredoka"
        readonly property string sans: "Quicksand"
        readonly property string serif: round
        readonly property string bubbly: round
        readonly property string symbols: "Material Symbols Rounded"

        readonly property int caption: 11
        readonly property int label: 12
        readonly property int body: 14
        readonly property int title: 16
        readonly property int heading: 22
        readonly property int hero: 44
    }

    readonly property QtObject size: QtObject {
        readonly property int gap: 8
        readonly property int icon: 20
        readonly property int iconLarge: 24
        readonly property int button: 36
        readonly property int puff: 46
        readonly property int tile: 64
    }

    // depth of the cloud frame around the screen; windows tile inside it
    readonly property QtObject frame: QtObject {
        readonly property int top: 70
        readonly property int left: 76
        readonly property int right: 34
        readonly property int bottom: 54

        // inner cloud edge: built around the window area, so it never reaches a window.
        // Keep gapsOut/windowRadius/windowBorder in step with Hyprland (general:gaps_out,
        // decoration:rounding (a smaller value is the safe side), general:border_size).
        readonly property int gapsOut: 10
        readonly property int windowRadius: 15
        readonly property int windowBorder: 2
        readonly property int sky: 8 // clear sky between the deepest bump (outline included) and a window
        readonly property int bumpDepth: 24 // how far bumps reach past the cloud's base line
        readonly property int puffMin: 14
        readonly property int puffMax: 38
        readonly property int puffBig: 52 // the occasional larger puff, and the corner clusters
        readonly property int seed: 1207 // same shape on every start
    }

    readonly property QtObject anim: QtObject {
        readonly property int fast: 160
        readonly property int normal: 320
        readonly property int slow: 520
        readonly property real overshoot: 1.6

        readonly property int enter: Easing.OutBack
        readonly property int exit: Easing.InCubic
        readonly property int smooth: Easing.OutCubic
    }
}
