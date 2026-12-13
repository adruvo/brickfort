@echo off
rem Bot runs for balance: who wins, how many lives are left after every wave.
rem   tools\balance.cmd 10          everything unlocked, careful and careless bot
rem   tools\balance.cmd 10 free     the toys a new free profile has
rem   tools\balance.cmd 10 demo     free profile with every free unlock
setlocal
cd /d "%~dp0.."
call "%~dp0_godot.cmd" || exit /b 1
set "RUNS=%~1"
if "%RUNS%"=="" set "RUNS=10"
"%GODOT_BIN%" --headless --path . -s res://tools/balance.gd -- %RUNS% %~2
exit /b %ERRORLEVEL%
