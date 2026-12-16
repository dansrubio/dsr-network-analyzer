// Doble de prueba de la shell: solo lo que usa el plugin. No es el original.
pragma Singleton
import QtQuick
QtObject {
    property string dmsBin: "dms"
    property var calls: []
    function runCommand(id, command, callback, debounceMs, timeoutMs) { calls.push(command); }
}
