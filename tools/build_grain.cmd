@echo off
rem Paints assets\textures\grain.png, the wear every surface of the room is made of.
setlocal
cd /d "%~dp0.."
call "%~dp0_godot.cmd" || exit /b 1
"%GODOT_BIN%" --headless --path . -s res://tools/build_grain.gd
exit /b %ERRORLEVEL%
