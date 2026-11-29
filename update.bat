@echo off
setlocal
if not "%~2"=="" goto usage
if /i "%~1"=="image" goto check
if /i "%~1"=="build" goto check

:usage
echo Usage: update.bat image^|build (run in the original Compose project). 1>&2
echo For Dockge, update the existing stack. For docker run, see the README. 1>&2
exit /b 2

:check
set "VTE_CONTAINER="
for /f "delims=" %%I in ('docker compose ps --all --quiet vte') do set "VTE_CONTAINER=%%I"
if not defined VTE_CONTAINER (
    echo No existing vte service in this Compose project. Check the original deployment and README. 1>&2
    exit /b 1
)
if /i "%~1"=="build" goto build
docker compose up -d --no-deps --no-build --pull always vte
exit /b %errorlevel%

:build
docker compose up -d --no-deps --build vte
exit /b %errorlevel%
