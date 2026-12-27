@echo off
rem Does every deed force another maze? The way of a deed run against the usual one.
rem   tools\deeds.cmd 16                      all fifteen deeds
rem   tools\deeds.cmd 24 kitchen              the three of a room, or a deed by its id
setlocal
cd /d "%~dp0.."
call "%~dp0_godot.cmd" || exit /b 1
"%GODOT_BIN%" --headless --path . -s res://tools/deeds.gd -- %*
exit /b %ERRORLEVEL%
