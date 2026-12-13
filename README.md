# Brickfort

A maze-building tower defense roguelite in a toy room. On a bedroom rug you snap toy
bricks into a maze while ants march out from under the bed toward the toy box, and the
toys you stand on the bricks shoot. Portrait on phones, landscape on desktop and Steam
Deck, from one build.

Godot 4.7.2 (standard build), GDScript only, statically typed. Every mesh, shader and
sound is made in code: the repository holds no textures and no audio files.

## State

First playable vertical slice (2026-12-13): the bedroom with 20 waves, 5 toys with 2
upgrades each, 6 kinds of bugs and the ant queen, 12 stickers, 11 brick shapes with 3
special studs, the toy shelf (meta unlocks for stars), a daily run with a leaderboard,
save and resume in the middle of a run, English and Slovak. What is missing is listed in
[docs/plan.md](docs/plan.md).

## Play

```
godot --path .                    or open the project in Godot and press F5
```

- Mouse or touch: drag a brick from the tray onto the rug, tap it to turn it, press
  Place. Tap a toy, then tap a brick. Tap a toy on the rug to upgrade or sell it.
- Keyboard: Enter picks and places, arrows or WASD move, Shift turns the brick or opens
  the rug cursor, Escape goes back or pauses.
- Gamepad: A picks and places, d-pad or stick moves, X turns or opens the cursor, B goes
  back, Start pauses.

## Requirements

- Godot 4.7.2 standard build. The scripts look in
  `%LOCALAPPDATA%\Programs\Godot\Godot_v4.7.2-stable_win64\`; set `GODOT_BIN` to the console
  executable if it is elsewhere.
- Python 3.9+ and `pip install "gdtoolkit==4.5.0"` for lint.
- Godot 4.7.2 export templates for Windows and Linux to export.
- `tools\fetch_godotsteam.cmd` once per clone for Steam builds (the game runs without it).

## Commands

```
tools\lint.cmd                    format check, lint, type check
tools\run_tests.cmd --headless    all tests (exit code 0 = green)
tools\coverage_report.cmd         every non-view class has a test
tools\autoplay.cmd                scripted playtest of the whole game, screenshots in out\autoplay
tools\autoplay.cmd 540x960        the same on a phone sized portrait window
tools\bench.cmd 300               frame time with 300 bugs on the rug
tools\balance.cmd 10              bot runs: wins and lives per wave
tools\export.cmd                  Windows + Linux builds in build\
tools\android.cmd debug           Android debug APK in build\android, then: tools\android.cmd run
tools\export.cmd demo             demo builds (feature tag "demo")
```

## Documentation

- [docs/gdd.md](docs/gdd.md): the game design: loop, toys, bugs, waves, stickers, meta
- [docs/plan.md](docs/plan.md): what is done, what is weak, what comes next
- [docs/architecture.md](docs/architecture.md): layers, the sim, the view, renderer choice
- [docs/testing.md](docs/testing.md): tests, balance, visual playtest, measured frame times
- [docs/release.md](docs/release.md): Steam demo, SteamPipe, leaderboards, Google Play unlock
- [docs/mobile.md](docs/mobile.md): Android and iOS builds, signing, the purchase
- [docs/steam-integration.md](docs/steam-integration.md): the Steam adapter and what was verified
- [CLAUDE.md](CLAUDE.md): conventions for coding agents

## Third party

- [gdUnit4](https://github.com/godot-gdunit-labs/gdUnit4) 6.2.3, MIT, in `addons/gdUnit4`
- [GodotSteam](https://codeberg.org/godotsteam/godotsteam) 4.24, MIT, fetched by a script;
  only its extension file and license are in `addons/godotsteam`
- [Fredoka](https://github.com/hafontia/Fredoka-One) font, SIL Open Font License 1.1,
  license in `assets/fonts/OFL.txt`

## License

All rights reserved. See [LICENSE](LICENSE).
