/*
 * File: SpeedGraph.qml
 *
 * Description:
 * Lightweight two-block bar graph that visualizes download and upload
 * speeds proportionally. Used inside the bar pill and the popout.
 *
 * Responsibilities:
 * - Render two vertical bars (rx and tx).
 * - Scale bar heights relative to the current maximum speed.
 * - Respect DMS theme colors and sizing.
 *
 * Dependencies:
 * - None.
 */

import QtQuick
import qs.Common

Item {
    id: root

    // ── API pública ─────────────────────────────────────────────────
    property var speed: ({ rx: 0, tx: 0 })
    property int barWidth: 4
    property int barSpacing: 2
    property color rxColor: Theme.primary
    property color txColor: Theme.tertiary

    // ── Dimensiones ─────────────────────────────────────────────────
    implicitWidth: barWidth * 2 + barSpacing
    implicitHeight: 16

    // ── Cálculo de escala ───────────────────────────────────────────
    // Usamos un máximo dinámico para que las barras no se desborden.
    // Si ambas velocidades son 0, las barras quedan en su altura mínima.
    readonly property real _maxSpeed: Math.max(speed.rx, speed.tx, 1)
    readonly property real _minBarHeight: 1

    // ── Dibujo ──────────────────────────────────────────────────────
    Canvas {
        id: canvas
        anchors.fill: parent
        antialiasing: true

        onPaint: {
            const ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);

            // Bloque: barra de bajada (rx)
            const rxHeight = Math.max(
                _minBarHeight,
                (speed.rx / _maxSpeed) * height
            );
            ctx.fillStyle = rxColor;
            ctx.fillRect(0, height - rxHeight, barWidth, rxHeight);

            // Bloque: barra de subida (tx)
            const txHeight = Math.max(
                _minBarHeight,
                (speed.tx / _maxSpeed) * height
            );
            ctx.fillStyle = txColor;
            ctx.fillRect(barWidth + barSpacing, height - txHeight, barWidth, txHeight);
        }

        // Redibujar cuando cambia la velocidad
        Connections {
            target: root
            function onSpeedChanged() {
                canvas.requestPaint();
            }
        }
    }
}