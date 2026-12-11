import QtQuick
import QtQuick.Layouts
import qs.config
import qs.components
import qs.services

// Month view hanging from the clock. Scroll or use the arrows to flip months.
Popout {
    id: root

    property int offset: 0
    readonly property date month: new Date(Time.now.getFullYear(), Time.now.getMonth() + offset, 1)

    name: "calendar"
    anchors.top: true
    margins.top: Tokens.frame.top - pad + Tokens.space.l
    onOpened: offset = 0

    Surface {
        puffy: true
        width: 300
        height: col.implicitHeight + Tokens.space.l * 2
        radius: Tokens.radius.xl
        pattern: "gingham"
        patternOpacity: 0.12

        WheelHandler {
            onWheel: e => root.offset += e.angleDelta.y > 0 ? -1 : 1
        }

        ColumnLayout {
            id: col

            anchors.fill: parent
            anchors.margins: Tokens.space.l
            spacing: Tokens.space.s

            RowLayout {
                Layout.fillWidth: true

                IconButton {
                    icon: "chevron_left"
                    size: 26
                    onClicked: root.offset--
                }

                Display {
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    text: Qt.formatDate(root.month, "MMMM yyyy").toLowerCase()
                    size: Tokens.font.title + 2
                }

                IconButton {
                    icon: "chevron_right"
                    size: 26
                    onClicked: root.offset++
                }
            }

            HeartDivider {
                Layout.fillWidth: true
            }

            GridLayout {
                Layout.fillWidth: true
                columns: 7
                rowSpacing: 2
                columnSpacing: 2

                Repeater {
                    model: ["mo", "tu", "we", "th", "fr", "sa", "su"]

                    Label {
                        required property string modelData

                        Layout.fillWidth: true
                        horizontalAlignment: Text.AlignHCenter
                        text: modelData
                        color: Tokens.color.textFaint
                        font.pixelSize: Tokens.font.caption
                        font.weight: Font.ExtraBold
                    }
                }

                Repeater {
                    // 6 weeks starting on the Monday before the 1st
                    model: 42

                    Item {
                        id: day

                        required property int index
                        readonly property int lead: (root.month.getDay() + 6) % 7
                        readonly property date date: new Date(root.month.getFullYear(), root.month.getMonth(), index - lead + 1)
                        readonly property bool inMonth: date.getMonth() === root.month.getMonth()
                        readonly property bool today: date.toDateString() === Time.now.toDateString()

                        Layout.fillWidth: true
                        implicitHeight: 32

                        Rectangle {
                            anchors.centerIn: parent
                            width: 30
                            height: 30
                            radius: 15
                            visible: day.today
                            color: Tokens.color.candy
                            border.width: Tokens.border.width
                            border.color: Tokens.color.pink
                        }

                        Label {
                            anchors.centerIn: parent
                            text: day.date.getDate()
                            color: day.today ? Tokens.color.text : day.inMonth ? Tokens.color.textSoft : Tokens.color.lilac
                            font.weight: day.today ? Font.Black : Font.Bold
                        }

                        Sticker {
                            visible: day.today
                            x: parent.width / 2 + 6
                            y: -3
                            name: "strawberry"
                            size: 14
                            tilt: 15
                        }
                    }
                }
            }
        }

        overlay: Sticker {
            x: -14
            y: -16
            name: "sakura-branch"
            size: 74
            tilt: -10
        }
    }
}
