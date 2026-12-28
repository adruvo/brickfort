@echo off
rem Scripted visual playtest with screenshots in out\autoplay\. Opens a real window.
rem   tools\autoplay.cmd                    1920x1080, the whole game (play)
rem   tools\autoplay.cmd 1280x800           Steam Deck size
rem   tools\autoplay.cmd 540x960            phone, portrait
rem   tools\autoplay.cmd 1280x800 smoke     the short walk CI runs
rem   tools\autoplay.cmd 540x960 first      a new player: first runs, shelf, first puzzle
rem   tools\autoplay.cmd 1920x1080 late     wave 20 of every room
rem   tools\autoplay.cmd 1280x800 release  settings, credits, demo end, a boss wave, endless results
rem   tools\autoplay.cmd 540x960 play-sk    any scenario in Slovak
rem   tools\autoplay.cmd 1920x1080 moments  frame sequences of the big moments, out\autoplay\moments
rem   tools\autoplay.cmd 1920x1080 endgame  late game, menu pages of a veteran, endless wave 31, demo end
rem   tools\autoplay.cmd 1920x1080 gallery  the same moments of every room, for before and after pictures
rem   tools\autoplay.cmd 540x960 touch      fingers only, portrait (540x1200 for a tall phone)
rem   tools\autoplay.cmd 1280x800 pad       a gamepad only (set SteamDeck=1 for the Deck labels)
rem   tools\autoplay.cmd 1280x800 padwin   a whole run won with a gamepad only
rem   tools\autoplay.cmd 1920x1080 night   a long night with its suitcase, by keys
rem   tools\autoplay.cmd 1280x800 play-still  any scenario in reduced motion
rem Steam is never used here: the playtest must not write stats or scores.
setlocal
cd /d "%~dp0.."
call "%~dp0_godot.cmd" || exit /b 1
set "SIZE=%~1"
if "%SIZE%"=="" set "SIZE=1920x1080"
set "SCENARIO=%~2"
if "%SCENARIO%"=="" set "SCENARIO=play"
set "NO_STEAM=1"
set "FIXED="
if "%SCENARIO:~0,7%"=="moments" set "FIXED=--fixed-fps 60"
if "%SCENARIO%"=="endgame" set "FIXED=--fixed-fps 60"
if "%SCENARIO:~0,7%"=="gallery" set "FIXED=--fixed-fps 60"
"%GODOT_BIN%" --path . --resolution %SIZE% %FIXED% -- --autoplay=%SCENARIO% --size=%SIZE%
exit /b %ERRORLEVEL%
