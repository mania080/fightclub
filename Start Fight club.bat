@echo off
chcp 65001 >nul
title Fight club
cd /d "%~dp0"
set "PY="
where py >nul 2>nul && set "PY=py -3"
if not defined PY ( where python >nul 2>nul && python -c "import sys; sys.exit(sys.version_info < (3, 9))" >nul 2>nul && set "PY=python" )
if not defined PY (
  echo Python 3 mangler. Installerer med winget ...
  winget install -e --id Python.Python.3.12 --accept-package-agreements --accept-source-agreements
  echo.
  echo Lukk dette vinduet og dobbeltklikk "Start Fight club.bat" igjen.
  pause
  exit /b 1
)
%PY% start.py %*
if errorlevel 1 pause
