// Doble de prueba de la shell: solo lo que usa el plugin. No es el original.
import QtQuick
Rectangle {
    id: root
    property string iconName: ""
    property string tooltipText: ""
    signal clicked
    implicitWidth: 28
    implicitHeight: 28
    radius: 14
    color: "transparent"
    Text {
        anchors.centerIn: parent
        color: "#9aa0a6"
        font.pixelSize: 16
        text: ({ more_vert: "⋮", edit: "✎", delete: "✕", close: "✕" })[root.iconName] || "•"
    }
    MouseArea { anchors.fill: parent; onClicked: root.clicked() }
}
