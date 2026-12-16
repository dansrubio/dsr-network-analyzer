// Doble de prueba de la shell: solo lo que usa el plugin. No es el original.
import QtQuick
MouseArea {
    property bool disabled: false
    property real cornerRadius: 0
    anchors.fill: parent
    enabled: !disabled
}
