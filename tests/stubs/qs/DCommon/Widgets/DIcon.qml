// Doble de prueba de la shell: solo lo que usa el plugin. No es el original.
import QtQuick
Rectangle {
    property string name: ""
    property int size: 16
    width: size; height: size; radius: size / 4
    implicitWidth: size; implicitHeight: size
    color: Qt.rgba(0.54, 0.71, 0.97, 0.35)
}
