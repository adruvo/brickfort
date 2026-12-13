@echo off
rem Bot runs for balance: who wins, how many lives are left after every wave.
rem   tools\balance.cmd 10                    everything unlocked, careful bot, bedroom
rem   tools\balance.cmd 10 careless           the careless bot too
rem   tools\balance.cmd 10 free               the toys a new free profile has (or: demo)
rem   tools\balance.cmd 10 kitchen step-4     a room and a step of the difficulty ladder
rem   tools\balance.cmd 10 ladder             one line per step of the ladder
rem   tools\balance.cmd 10 quiet toys         sums only, with the damage of every variant
setlocal
cd /d "%~dp0.."
call "%~dp0_godot.cmd" || exit /b 1
set "RUNS=%~1"
if "%RUNS%"=="" set "RUNS=10"
"%GODOT_BIN%" --headless --path . -s res://tools/balance.gd -- %RUNS% %2 %3 %4 %5
exit /b %ERRORLEVEL%
