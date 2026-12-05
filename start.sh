#!/bin/sh
# Linux: ./start.sh   (eller: sh start.sh)
cd "$(dirname "$0")" || exit 1
command -v python3 >/dev/null 2>&1 || { echo "Python 3 mangler. Installer pakken python3 med pakkebehandleren din."; exit 1; }
exec python3 start.py "$@"
