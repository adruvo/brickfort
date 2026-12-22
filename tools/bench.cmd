@echo off
rem Performance bench with N bugs on the rug (default 300). Prints frame times.
rem   tools\bench.cmd 300 phone    the phone profile: portrait, the work of a 60 fps frame, no cap, MSAA 2x
setlocal
cd /d "%~dp0.."
call "%~dp0_godot.cmd" || exit /b 1
set "COUNT=%~1"
if "%COUNT%"=="" set "COUNT=300"
set "NO_STEAM=1"
if /i "%~2"=="phone" (
    "%GODOT_BIN%" --path . --resolution 540x960 -- --bench=%COUNT% --phone
    exit /b %ERRORLEVEL%
)
"%GODOT_BIN%" --path . -- --bench=%COUNT%
exit /b %ERRORLEVEL%
