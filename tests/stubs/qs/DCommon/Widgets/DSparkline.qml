// Doble de prueba de la shell: solo lo que usa el plugin. No es el original.
import QtQuick
Canvas {
    property var values: []
    property var secondaryValues: []
    property int historyLength: 0
    property real maximum: 0
    property color lineColor: "#8ab4f8"
    property color secondaryLineColor: "#d7aefb"
    property real lineWidth: 2
    onValuesChanged: requestPaint()
    onPaint: {
        const c = getContext("2d");
        c.reset();
        const slots = Math.max(2, historyLength, values.length);
        for (const series of [[values, lineColor], [secondaryValues, secondaryLineColor]]) {
            c.beginPath();
            c.strokeStyle = series[1];
            series[0].forEach((v, i) => {
                const x = width - (series[0].length - 1 - i) * width / (slots - 1);
                const y = height - (v || 0) / (maximum || 1) * height;
                i ? c.lineTo(x, y) : c.moveTo(x, y);
            });
            c.stroke();
        }
    }
}
