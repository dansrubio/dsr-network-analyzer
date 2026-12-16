// Doble de prueba de la shell: solo lo que usa el plugin. No es el original.
import QtQuick
Rectangle {
    id: root
    property alias text: input.text
    property string placeholderText: ""
    property int echoMode: TextInput.Normal
    property bool showPasswordToggle: false
    signal accepted
    function forceActiveFocus() { input.forceActiveFocus(); }
    implicitHeight: 36
    radius: 8
    color: "#1a1c20"
    border.color: "#3c4043"
    Text { x: 10; anchors.verticalCenter: parent.verticalCenter; visible: input.text === ""; text: root.placeholderText; color: "#6b7077"; font.pixelSize: 12 }
    TextInput { id: input; anchors.fill: parent; anchors.margins: 10; color: "#e8eaed"; font.pixelSize: 12; clip: true; onAccepted: root.accepted() }
}
