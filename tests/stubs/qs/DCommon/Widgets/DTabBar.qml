// Doble de prueba de la shell: solo lo que usa el plugin. No es el original.
import QtQuick
Row {
    id: root
    property var model: []
    property int currentIndex: 0
    signal tabClicked(int index)
    Repeater {
        model: root.model
        Rectangle {
            required property var modelData
            required property int index
            width: (root.width - root.spacing * (root.model.length - 1)) / root.model.length
            height: 40
            color: "transparent"
            Text { anchors.centerIn: parent; text: parent.modelData.text; font.pixelSize: 12; color: root.currentIndex === parent.index ? "#8ab4f8" : "#9aa0a6" }
            Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: root.currentIndex === parent.index ? 3 : 1; color: root.currentIndex === parent.index ? "#8ab4f8" : "#3c4043" }
            MouseArea { anchors.fill: parent; onClicked: root.tabClicked(parent.index) }
        }
    }
}
