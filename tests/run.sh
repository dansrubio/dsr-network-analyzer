#!/usr/bin/env bash
# Pruebas del plugin sin la shell: usa los dobles de tests/stubs.
# Necesita qmltestrunner (Qt 6 declarative dev tools).
#   tests/run.sh            todas las pruebas
#   DSR_SHOTS=1 tests/run.sh  además guarda capturas en tests/shots/
set -euo pipefail
cd "$(dirname "$0")/.."
runner="$(command -v qmltestrunner || echo /usr/lib/qt6/bin/qmltestrunner)"
rm -rf tests/shots
if [ "${DSR_SHOTS:-}" = 1 ]; then mkdir -p tests/shots; fi
QT_QPA_PLATFORM=offscreen "$runner" -import tests/stubs -input tests/unit
