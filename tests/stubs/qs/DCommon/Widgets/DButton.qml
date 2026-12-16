// Doble de prueba de la shell: solo lo que usa el plugin. No es el original.
import QtQuick
Rectangle {
    id: root
    property string text: ""
    property string iconName: ""
    property string variant: "filled"
    signal clicked
    implicitWidth: label.implicitWidth + 24
    implicitHeight: 32
    radius: 16
    opacity: enabled ? 1 : 0.4
    color: variant === "filled" ? "#8ab4f8" : "#3b4252"
    Text { id: label; anchors.centerIn: parent; text: root.text; font.pixelSize: 12; color: root.variant === "filled" ? "#10131a" : "#e8eaed" }
    MouseArea { anchors.fill: parent; onClicked: root.clicked() }
}
