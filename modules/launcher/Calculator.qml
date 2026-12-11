import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.config
import qs.components
import qs.services

// Answers come from qalc, so units and currencies work too.
Surface {
    id: root

    property string expression
    property string result: ""

    function copy(): void {
        if (!result)
            return;
        Quickshell.clipboardText = result;
        Shell.close("launcher");
    }

    implicitHeight: 84
    radius: Tokens.radius.l
    shadow: false
    color: Tokens.color.butter
    borderColor: Qt.darker(Tokens.color.butter, 1.08)

    onExpressionChanged: debounce.restart()

    Timer {
        id: debounce

        interval: 120
        onTriggered: {
            if (!root.expression.trim()) {
                root.result = "";
                return;
            }
            qalc.command = ["qalc", "-t", root.expression];
            qalc.running = true;
        }
    }

    Process {
        id: qalc

        stdout: StdioCollector {
            onStreamFinished: root.result = text.trim()
        }
    }

    RowLayout {
        anchors.fill: parent
        anchors.margins: Tokens.space.l
        spacing: Tokens.space.m

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0

            Label {
                Layout.fillWidth: true
                text: root.expression || "type some maths…"
                color: Tokens.color.textSoft
                font.pixelSize: Tokens.font.label
            }

            Display {
                Layout.fillWidth: true
                text: root.result ? `= ${root.result}` : "= ?"
                size: Tokens.font.heading + 2
            }
        }

        Label {
            visible: root.result !== ""
            text: "↵ copy"
            color: Tokens.color.textSoft
            font.pixelSize: Tokens.font.caption
        }
    }
}
