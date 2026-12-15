#!/usr/bin/env python3
"""Smoke test real del Ping: ejecuta el `ping` del sistema a través de PingService.

Agrega un destino (por defecto https://www.google.com) y comprueba que pasa de
"pending" a "online" con latencia mayor que 0. Sale con código 0 si lo consigue.

Comandos: python3 tests/live_ping.py [host o URL]
Quién puede usarlo: cualquier usuario con salida ICMP; no necesita root.
Depende de: PySide6, modules/services/PingService.qml, utils/Helpers.js, los
dobles de tests/stubs y el binario `ping`.
"""

import subprocess
import sys
from pathlib import Path

from PySide6.QtCore import QObject, QTimer, QUrl, Slot
from PySide6.QtGui import QGuiApplication
from PySide6.QtQml import QQmlApplicationEngine

TESTS = Path(__file__).resolve().parent


class Shell(QObject):
    """Ejecuta las órdenes que en la shell real ejecuta Proc."""

    @Slot("QStringList", result="QVariantList")
    def run(self, command: list[str]) -> list:
        print("$", " ".join(command))
        done = subprocess.run(command, capture_output=True, text=True, timeout=15, check=False)
        print(done.stdout.strip())
        return [done.stdout, done.returncode]

    @Slot(str)
    def finish(self, message: str) -> None:
        print(message)
        QGuiApplication.exit(0 if message.startswith("OK") else 1)


QML = """
import QtQuick
import "../modules/services"

QtObject {
    id: root
    property var service: PingService {
        active: true
        pluginId: "live"
        interval: 2000
        runner: (command, callback) => { const r = shell.run(command); Qt.callLater(callback, r[0], r[1]); }
        pluginService: ({ savePluginData: (id, key, value) => root.service.servers = value })
        onResultsChanged: {
            for (const host in results) {
                const result = results[host];
                if (result.status === "online" && result.last > 0)
                    shell.finish("OK " + host + " " + result.last + " ms");
                else if (result.status === "offline")
                    shell.finish("FAIL " + host + " " + result.error);
            }
        }
    }
    Component.onCompleted: {
        const error = service.addTarget(target, "", 0, 0);
        if (error) shell.finish("FAIL " + error);
    }
}
"""


def main(argv: list[str]) -> int:
    app = QGuiApplication(["live_ping", "-platform", "offscreen"])
    shell = Shell()
    engine = QQmlApplicationEngine()
    engine.addImportPath(str(TESTS / "stubs"))
    context = engine.rootContext()
    context.setContextProperty("shell", shell)
    context.setContextProperty("target", argv[0] if argv else "https://www.google.com")
    QTimer.singleShot(20000, lambda: shell.finish("FAIL sin respuesta en 20 s"))
    engine.loadData(QML.encode(), QUrl.fromLocalFile(str(TESTS / "live.qml")))
    if not engine.rootObjects():
        return 2
    return app.exec()


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
