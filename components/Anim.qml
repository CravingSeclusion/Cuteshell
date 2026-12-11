import QtQuick
import qs.config

// The one bouncy easing used everywhere.
NumberAnimation {
    duration: Tokens.anim.normal
    easing.type: Tokens.anim.enter
    easing.overshoot: Tokens.anim.overshoot
}
