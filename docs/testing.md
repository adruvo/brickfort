# Testing

Four layers, from fast to slow. All of them are run by CI except the Windows screenshots.

| Layer | Command | What it proves |
| --- | --- | --- |
| Lint and type check | `tools\lint.cmd` | Format, style, every script compiles with unsafe code as errors |
| Unit and integration tests | `tools\run_tests.cmd --headless` | Rules, save, settings, platform, store, UI navigation |
| Coverage report | `tools\coverage_report.cmd` | Every non-view class is named in a test |
| Visual playtest | `tools\autoplay.cmd` | The real game is played: menu, building, waves, loss, shelf, win, daily; screenshots |

## Lint and type check

```
pip install "gdtoolkit==4.5.0"
tools\lint.cmd            check
tools\lint.cmd --fix      run gdformat in place first
```

Three steps: `gdformat --check src test tools`, `gdlint src test tools` (rules in
`.gdlintrc`, line length 100), then `tools/check_scripts.gd` loads every script in `src/`,
`test/` and `tools/` and fails if one does not compile.

The type check is strict because `project.godot` turns these GDScript warnings into errors
(addons are excluded through `directory_rules`): `untyped_declaration`,
`unsafe_property_access`, `unsafe_method_access`, `unsafe_cast`, `unsafe_call_argument`.
In practice: declare every type, and narrow a `Variant` before using it:

```gdscript
var raw: Variant = data.get("score", 0)
if raw is int:
	var score: int = raw
```

gdtoolkit 4.5.0 parses all syntax used in the project on Godot 4.7.2, including typed
dictionaries. If a newer syntax ever breaks `gdformat`, do not use that syntax.

## Tests (gdUnit4 6.2.3)

```
tools\run_tests.cmd --headless                              all tests, no window (CI mode)
tools\run_tests.cmd                                         all tests in a real window
tools\run_tests.cmd --headless res://test/unit              one folder
tools\run_tests.cmd --headless res://test/unit/sim_rng_test.gd
```

Exit code 0 means all passed, 100 means failures. HTML and XML reports go to `reports/`.

What the script runs, verified on Windows with Godot 4.7.2:

```
godot --headless --path . --import
godot --headless --path . -s -d --remote-debug tcp://127.0.0.1:0 ^
    res://addons/gdUnit4/bin/GdUnitCmdTool.gd -a res://test -c --ignoreHeadlessMode
```

Facts found while setting this up:

- The stock `addons\gdUnit4\runtest.cmd -a res://test -c` (with `GODOT_BIN` set) works and
  opens a window. It cannot run headless because it passes its arguments to the test tool,
  not to the engine.
- Headless without `--ignoreHeadlessMode` aborts with exit code 103 ("Headless mode is not
  supported"). With the flag, all tests here pass headless, including the scene runner
  tests: they send key and gamepad events through `Input.parse_input_event`, which works
  without a display. Tests that need real mouse positions or rendering would not; put such
  checks in the autoplay run instead.
- `--remote-debug tcp://127.0.0.1:0` only stops Godot from opening its interactive
  debugger on a script error. The two "remote port" error lines it prints are expected.
- The import step must run first so new `class_name` scripts and the translations exist.
- A failing test that leaves the tree paused can keep a windowed run from exiting. The
  suites unpause in `after_test`; keep that when adding pause related tests.

### Layout

```
test/unit/           one suite per class or small group of classes
test/integration/    scene runner suites: menu navigation, game flow
test/fixtures/       saves/v1.json ... one file per save version, broken files, FakeSteam
```

### Rules for tests

- Tests are statically typed like the rest of the code.
- Never touch the real user files: suites that use `Settings` or `Save` call
  `Settings.use_path(...)` / `Save.use_path(...)` with a path from `create_temp_dir`.
- Scene runner suites set `Settings.set_reduced_motion(true)` so tweens do not add timing.
- A scene under test must not change scenes (`SceneRouter.go_to` would replace the test
  runner). Scene changes are covered by the autoplay run.
- Game scenes pause when the window loses focus. Suites that load them set
  `DevTools.force_automated = true`.
- Save format: every version has a fixture and a test that loads it
  (`test_every_version_has_a_fixture` fails when one is missing).
- Platform code is tested against `NullBackend` and, for the Steam adapter, against
  `test/fixtures/fake_steam.gd`, which mirrors the GodotSteam method and signal names.
  Test runs set `NO_STEAM=1` and never use a real Steam account. The real client is
  checked by hand with `tools\steam_check.cmd` (see `docs/steam-integration.md`).

## Coverage report

GDScript has no working line coverage tool, so the template uses a simple rule:

```
tools\coverage_report.cmd
```

lists every script in `src/` and whether any test file names its class (or autoload). The
command fails when a class outside the view folders (`src/game`, `src/ui/main_menu`,
`settings`, `pause`, `dialogs`, `widgets`) is not named. It must stay at 100 percent. It is
a floor, not a proof: it shows that a test exists, not that the test is good.

## Balance test

`test/unit/balance_test.gd` plays whole runs headless with `TdBot` in both rooms at steps 0,
3, 6 and 10 of the ladder and asserts that the normal game is winnable, that every band is
harder than the one before and that the top is rarely won. It also checks run length, income,
the free toy set (gets far, but with fewer lives) and the careless bot (random bricks,
soldiers only), which never survives.

```
tools\balance.cmd 14 ladder            a table of all steps in the bedroom
tools\balance.cmd 14 ladder kitchen    the same in the kitchen
tools\balance.cmd 8 toys quiet step-6  what every toy variant dealt on step 6
tools\balance.cmd 8 free careless      the starting toy set, then the careless bot
```

Use it when changing any number in `src/data/`. Won runs of 14 on 2026-12-13 (careful bot,
everything unlocked, seeds 1000 to 1013):

| Step | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Bedroom | 14 | 14 | 11 | 10 | 8 | 5 | 3 | 7 | 5 | 2 | 2 |
| Kitchen | 12 | 11 | 8 | 10 | 10 | 9 | 8 | 4 | 2 | 1 | 0 |

14 runs are a small sample: differences of two or three wins between neighbours are noise.
A person builds better mazes than the greedy bot, but no person has played a whole run yet:
see `docs/plan.md`.

## Visual playtest

```
tools\autoplay.cmd                 1920x1080, the whole game, screenshots in out\autoplay
tools\autoplay.cmd 1280x800        Steam Deck size
tools\autoplay.cmd 540x960         phone in portrait
tools\autoplay.cmd 1280x800 smoke  the short walk that CI runs
tools\screenshots.cmd              all three sizes into out\screens\<size>
```

`tools/autoplay.gd` is attached when the game starts with `-- --autoplay=smoke` or
`--autoplay=play`. It sends real mouse, key and gamepad events, checks what it expects
after each step and saves a PNG with `get_viewport().get_texture().get_image()` after
`RenderingServer.frame_post_draw`. It needs a real window (not `--headless`). It uses its
own settings and save files and always runs with `NO_STEAM=1`. Exit code 0 and the line
`AUTOPLAY OK` mean every step saw what it expected.

- `smoke`: menu, toy shelf, settings (also in Slovak), a brick dragged with the mouse and
  turned by a tap, a brick placed with the keyboard, toys bought with the mouse, a wave,
  2x speed, a toy upgraded, the gamepad cursor, pause, back to the menu.
- `play`: smoke, then Continue from the save (bricks, toys and wave are compared), an
  unattended run that is lost, the results, stars spent on the toy shelf, the full game
  screen, a whole run won by `TdBot` at 8x speed with screenshots of the busiest moments,
  the menu after the win, the room select screen, a whole run in the kitchen, the statistics,
  a daily run and its results with the leaderboard. About 5 minutes.
- `looks`: both rooms, all 40 toy variants side by side and every bug (normal, champion,
  hurt) in six pictures. For a quick look while working on the art.

The bot only decides what to build in the long run; the first bricks, toys, menus and
dialogs are driven by input events like a player's.

The screenshots are for looking at. After any visible change open them and check: nothing
clipped or overlapping at 1280x800 and in portrait, focus ring visible, text readable,
bugs and toys readable against the rug. `out/` is ignored by git and by Godot.

## Performance bench

```
tools\bench.cmd 300
```

`tools/bench.gd` builds a late game maze with `TdBot` in the kitchen (58 bricks, 21 toys), keeps N bugs
alive on it, steps the sim at 2x speed and prints average, p95 and worst frame time, the
script cost per frame and `Performance` monitors. Vsync is off for the run.

Measured on 2026-12-13, Windows desktop PC with a mid-range discrete GPU, Compatibility
renderer, MSAA 4x:

| Bugs | View | avg ms | p95 ms | worst ms | script ms per frame | draw calls |
| --- | --- | --- | --- | --- | --- | --- |
| 324 | 1920x1080 | 2.89 | 4.06 | 5.12 | 1.66 | 171 |

That is far inside the 16.6 ms budget of 60 fps on the desktop. No phone was measured:
the script cost (1.7 ms here) is the part that scales with a slower CPU, and the draw
call count does not grow with the number of bugs. Measure on a real phone before release.

## CI

`.github/workflows/ci.yml` on every push to `main` and every pull request (Ubuntu,
`chickensoft-games/setup-godot@v2`, Godot 4.7.2 without .NET, export templates included):

1. `gdformat --check`, `gdlint`
2. import, type check, all tests headless, coverage report
3. export Windows and Linux (full and demo), start the Linux build headless for 120 frames
4. upload test reports and builds as artifacts

A second job runs the autoplay smoke walk under `xvfb` at 1280x800 and uploads the screenshots.
It uses software rendering and is marked `continue-on-error`: it informs, it does not block.
