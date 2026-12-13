/*
 * File: SpeedTestService.qml
 *
 * Description:
 * On demand download and upload test against speed.cloudflare.com.
 *
 * Dependencies:
 * - curl
 */

import QtQuick
import qs.Common

QtObject {
    id: root

    property int sizeMB: 10          // bajada; la subida usa la mitad
    property bool running: false
    property bool failed: false
    property real download: -1       // bytes por segundo
    property real upload: -1
    readonly property int totalMB: sizeMB + Math.ceil(sizeMB / 2)

    function start() {
        if (running) return;
        running = true;
        failed = false;
        download = -1;
        upload = -1;

        const down = Math.round(sizeMB) * 1000000;
        const up = Math.ceil(sizeMB / 2) * 1000000;
        _curl(["curl", "-fsS", "--max-time", "60", "-o", "/dev/null", "-w", "%{speed_download}",
               "https://speed.cloudflare.com/__down?bytes=" + down], speed => {
            root.download = speed;
            // Los tamaños son números calculados aquí: no hay texto del usuario en la orden
            root._curl(["sh", "-c", "head -c " + up + " /dev/zero | curl -fsS --max-time 60 -o /dev/null -w '%{speed_upload}' --data-binary @- https://speed.cloudflare.com/__up"], result => {
                root.upload = result;
                root.running = false;
            });
        });
    }

    function _curl(command, next) {
        Proc.runCommand(null, ["env", "LC_ALL=C"].concat(command), (stdout, exitCode) => {
            const speed = parseFloat(stdout);
            if (exitCode !== 0 || !(speed > 0)) {
                root.failed = true;
                root.running = false;
                return;
            }
            next(speed);
        }, 50, 70000);
    }
}
