// Doble de prueba de la shell: solo lo que usa el plugin. No es el original.
pragma Singleton
import QtQuick
QtObject {
    function resolveTerminal() { return "xterm"; }
}
