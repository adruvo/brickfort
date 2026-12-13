@echo off
rem Bot runs for balance: who wins, how many lives are left.
rem   tools\balance.cmd 48                    everything unlocked, both bots, bedroom
rem   tools\balance.cmd 48 ladder rooms       a line per bot for every step of both rooms
rem   tools\balance.cmd 48 novice free        a new player with the starting toys
rem   tools\balance.cmd 24 kitchen step-4     a room and a step of the difficulty ladder
rem   tools\balance.cmd 24 mazer toys         the damage of every toy variant
rem   tools\balance.cmd 24 endless rooms       how far the endless run goes
rem   tools\balance.cmd 24 twists              every rule of the weekly run on its own
rem   tools\balance.cmd 24 each               one line per run
setlocal
cd /d "%~dp0.."
call "%~dp0_godot.cmd" || exit /b 1
set "RUNS=%~1"
if "%RUNS%"=="" set "RUNS=24"
"%GODOT_BIN%" --headless --path . -s res://tools/balance.gd -- %RUNS% %2 %3 %4 %5 %6 %7
exit /b %ERRORLEVEL%
