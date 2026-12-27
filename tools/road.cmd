@echo off
rem Players who follow the big card of the menu from the first run to the ending.
rem   tools\road.cmd 8 each                   the timeline of eight players
rem   tools\road.cmd 4 hours-8 each           on to hour eight
setlocal
cd /d "%~dp0.."
call "%~dp0_godot.cmd" || exit /b 1
"%GODOT_BIN%" --headless --path . -s res://tools/road.gd -- %*
exit /b %ERRORLEVEL%
