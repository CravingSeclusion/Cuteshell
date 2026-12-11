import QtQuick
import qs.config

// Sunken stitched field. Forward `text`, `accepted` and focus to the inner input.
Surface {
    id: root

    property alias text: input.text
    property alias input: input
    property string placeholder
    property string icon
    property bool secret: false

    signal accepted

    implicitHeight: 38
    radius: Tokens.radius.full
    shadow: false
    stitchInset: 4
    color: Tokens.color.surfaceSunken
    borderColor: input.activeFocus ? Tokens.color.pink : Tokens.color.line

    function focusInput(): void {
        input.forceActiveFocus();
    }

    Icon {
        id: lead

        visible: root.icon !== ""
        x: Tokens.space.m
        anchors.verticalCenter: parent.verticalCenter
        name: root.icon
        color: Tokens.color.textSoft
    }

    TextInput {
        id: input

        anchors.left: lead.visible ? lead.right : parent.left
        anchors.right: parent.right
        anchors.leftMargin: lead.visible ? Tokens.space.s : Tokens.space.l
        anchors.rightMargin: Tokens.space.l
        anchors.verticalCenter: parent.verticalCenter
        color: Tokens.color.text
        selectionColor: Tokens.color.candy
        selectedTextColor: Tokens.color.text
        font.family: Tokens.font.sans
        font.pixelSize: Tokens.font.body + 1
        font.weight: Font.DemiBold
        echoMode: root.secret ? TextInput.Password : TextInput.Normal
        passwordCharacter: "♥"
        clip: true
        onAccepted: root.accepted()

        Text {
            anchors.verticalCenter: parent.verticalCenter
            visible: !input.text && !input.preeditText
            text: root.placeholder
            color: Tokens.color.textFaint
            font: input.font
        }
    }
}
