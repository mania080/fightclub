#!/bin/sh
# macOS: dobbeltklikk i Finder. Første gang: høyreklikk > Åpne hvis macOS spør.
cd "$(dirname "$0")" || exit 1
if ! command -v python3 >/dev/null 2>&1; then
  echo "Python 3 mangler. Installer fra https://www.python.org/downloads/ eller: brew install python"
  read -r _
  exit 1
fi
exec python3 start.py "$@"
