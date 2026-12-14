@echo off
rem Careers of new players: runs until the first win, with the toy shelf in between.
rem   tools\career.cmd 64                     the novice bot in the bedroom
rem   tools\career.cmd 64 alone               without the gifts of Teddy's parcel
rem   tools\career.cmd 64 kitchen             the next room, with what was unlocked before
setlocal
cd /d "%~dp0.."
call "%~dp0_godot.cmd" || exit /b 1
set "CAREERS=%~1"
if "%CAREERS%"=="" set "CAREERS=64"
"%GODOT_BIN%" --headless --path . -s res://tools/career.gd -- %CAREERS% %2 %3 %4 %5
exit /b %ERRORLEVEL%
