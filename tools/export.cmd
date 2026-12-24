@echo off
rem Exports release builds into build\. Needs the Godot 4.7.2 export templates.
rem   tools\export.cmd           Windows + Linux full game
rem   tools\export.cmd demo      Windows + Linux demo (feature tag "demo")
setlocal
cd /d "%~dp0.."
call "%~dp0_godot.cmd" || exit /b 1
rem Steam builds need the GodotSteam binaries. Without them the export still works, on NullBackend.
call "%~dp0fetch_godotsteam.cmd" || echo WARNING: exporting without GodotSteam.
"%GODOT_BIN%" --headless --path . --import >nul 2>&1
rem Godot keeps converted scenes from earlier exports, and one of them can hold the old id of a script.
rem So every export converts them afresh.
if exist .godot\exported rmdir /s /q .godot\exported
if /i "%~1"=="demo" goto demo

if not exist build\windows mkdir build\windows
if not exist build\linux mkdir build\linux
"%GODOT_BIN%" --headless --path . --export-release "Windows Desktop" build/windows/Brickfort.exe || exit /b 1
"%GODOT_BIN%" --headless --path . --export-release "Linux" build/linux/Brickfort.x86_64 || exit /b 1
if not exist build\windows\Brickfort.exe exit /b 1
if not exist build\linux\Brickfort.x86_64 exit /b 1
call :first_run build\windows\Brickfort.exe || exit /b 1
echo Export OK: build\windows and build\linux
exit /b 0

:demo
if not exist build\windows-demo mkdir build\windows-demo
if not exist build\linux-demo mkdir build\linux-demo
"%GODOT_BIN%" --headless --path . --export-release "Windows Desktop Demo" build/windows-demo/BrickfortDemo.exe || exit /b 1
"%GODOT_BIN%" --headless --path . --export-release "Linux Demo" build/linux-demo/BrickfortDemo.x86_64 || exit /b 1
if not exist build\windows-demo\BrickfortDemo.exe exit /b 1
if not exist build\linux-demo\BrickfortDemo.x86_64 exit /b 1
call :first_run build\windows-demo\BrickfortDemo.exe || exit /b 1
echo Export OK: build\windows-demo and build\linux-demo
exit /b 0

rem A script error that the editor only reports can end a release build at once. So the finished file is
rem started for a few seconds, with its own empty save folder.
:first_run
set "NO_STEAM=1"
set "APPDATA=%CD%\build\first_run"
if not exist build\first_run mkdir build\first_run
"%~1" --headless --quit-after 300 >build\first_run\out.log 2>&1
if not "%errorlevel%"=="0" goto broken
exit /b 0
:broken
echo ERROR: %~1 does not start, see build\first_run\out.log
exit /b 1
