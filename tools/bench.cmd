@echo off
rem Performance bench with N bugs on the rug (default 300). Prints frame times.
setlocal
cd /d "%~dp0.."
call "%~dp0_godot.cmd" || exit /b 1
set "COUNT=%~1"
if "%COUNT%"=="" set "COUNT=300"
set "NO_STEAM=1"
"%GODOT_BIN%" --path . -- --bench=%COUNT%
exit /b %ERRORLEVEL%
