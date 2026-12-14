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

`test/unit/balance_test.gd` plays whole runs headless with `TdBot` in every room at steps 0,
3, 6 and 10 (16 runs each, on all cores) of the ladder and asserts that the normal game is winnable, that every band is
harder than the one before and that the top is rarely won. It also checks run length, income,
the free toy set (gets far, but with fewer lives) and the careless bot (random bricks,
soldiers only), which never survives. `plan_test.gd` checks that endless runs end.

```
tools\balance.cmd 64 ladder rooms        a table of all steps in all rooms, both bots
tools\balance.cmd 48 endless rooms       how many waves the endless run lasts
tools\balance.cmd 32 twists              every rule of the weekly run on its own
tools\balance.cmd 96 novice free rooms   a new player with the starting toys
tools\balance.cmd 64 kitchen toys step-3 what every toy variant dealt
tools\balance.cmd 64 without-jack        is a toy worth its place?
```

Four bots play differently: `mazer` builds the longest way and spreads toys, `focus` builds
around a few upgraded toys, `novice` looks one step ahead, saves badly and takes the first
sticker, `careless` drops bricks anywhere. Runs use 12 threads; every run has its own seed.

Won runs of 64 per cell on 2026-12-14, everything unlocked, seeds 1000 to 1063, in percent,
`mazer / focus`:

| Step | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Bedroom | 97 / 94 | 89 / 91 | 84 / 77 | 83 / 73 | 69 / 55 | 47 / 41 | 34 / 36 | 25 / 23 | 19 / 22 | 6 / 9 | 5 / 8 |
| Kitchen | 95 / 100 | 95 / 100 | 89 / 98 | 83 / 91 | 64 / 73 | 41 / 56 | 33 / 45 | 28 / 42 | 23 / 48 | 13 / 22 | 3 / 8 |
| Bathroom | 94 / 94 | 94 / 94 | 89 / 81 | 81 / 84 | 78 / 56 | 58 / 30 | 45 / 25 | 36 / 17 | 27 / 16 | 14 / 9 | 6 / 5 |
| Attic | 88 / 91 | 88 / 86 | 72 / 77 | 67 / 67 | 47 / 55 | 34 / 39 | 27 / 27 | 16 / 20 | 13 / 27 | 5 / 9 | 2 / 9 |

With 64 runs one value is good to about 6 points either way (12 in the middle of the scale).
The bedroom, the first room, used to be the hardest at the normal step (83 / 72) and step 10
was won by 0 to 2%. What holds now: the attic is the hardest room on nearly every step, every
room falls with the steps, and the better bot wins 6 to 9% of step 10. What does not: from
step 5 on the kitchen is easier than the bedroom, mostly because `focus` is good at it.

A new player with the starting toys and no parcel (`free novice`, 64 runs): bedroom 39%,
bathroom 22%, attic 27%, kitchen 16%. `mazer` with the starting toys wins 73% in the bedroom.

Endless was last measured before these changes, 32 runs of `mazer` per room: 10 to 13 waves on
average, best 18. No run lasts forever: an earlier version without the loss of grip let one
`focus` run reach wave 126.

Is the surprise box worth its place? Won runs on step 3 with everything unlocked, with the box
and `without-jack`, 128 runs per cell on seeds 5000 to 5127 (2026-12-14):

| | Bedroom, mazer | Bedroom, focus | Kitchen, mazer | Kitchen, focus |
| --- | --- | --- | --- | --- |
| with | 77% | 72% | 70% | 75% |
| without | 66% | 65% | 70% | 64% |

Together 375 against 340 wins of 512, 7 points more. The old box, which swallowed one bug,
made no difference (348 against 339). The kitchen was made a little easier after this
measurement, for both rows alike. Without the rule that a bug flies less far every time, one
box held a slow bug for good: the snails of a puzzle box needed five times their health.

A person builds better mazes than a bot, but no person has played a whole run yet: see
`docs/plan.md`.

### Careers of new players

```
tools\career.cmd 64                 new players in the bedroom until their first win
tools\career.cmd 64 max-10 kitchen  the same in another room
tools\career.cmd 64 free            with the limits of the free version
tools\career.cmd 64 alone           without the gifts of the parcel
```

`tools/career.gd` gives `novice` a fresh profile, lets it play, spends the stars on the shelf
like a player would and repeats until the first win. Measured on 2026-12-14, 64 careers per
room, every career starts in that room with nothing unlocked:

| | Won the first run | By run 3 | Median | 80% by |
| --- | --- | --- | --- | --- |
| Bedroom | 36% | 86% | run 2 | run 3 |
| Kitchen | 25% | 66% | run 3 | run 4 |
| Bathroom | 33% | 92% | run 2 | run 3 |
| Attic | 42% | 73% | run 2 | run 4 |

The kitchen is the steepest one for a new player: snails and fruit flies ask for the right
toys early. Before this round the median in the bedroom was run 4.

## Puzzle boxes

`test/unit/puzzle_test.gd` plays every box three times: the stored solution has to win, an
empty floor and the naive layout (which uses every brick and toy) have to lose. It also tries
random layouts. `tools/puzzle_lab.gd` is how the numbers were found:

```
godot --headless --path . -s res://tools/puzzle_lab.gd -- 500 find hairpin
godot --headless --path . -s res://tools/puzzle_lab.gd -- 1000 check
```

`find` raises the health of the bugs until only a few random layouts still win and prints
the strongest layout as a picture and as rows for the catalog. `check` plays the boxes as
they are stored and counts two kinds of layouts: random ones, and clever ones that look for
the longest way and the best view for the toys.

`check hp-2.5` tries another health without storing it.

Measured on 2026-12-14 with 400 to 1000 layouts per box: random ones win 6.4% in the first box
and at most 2.2% in the others. Clever ones, which only "make the way as long as you can", win
40% in the first box, which teaches just that, and 0 to 30% in the others. Before, over half of
them won in Three doors, Hairpin, Drum circle, Two holes, Dust storm and Queen's tea.

| Box | clever before | clever now |
| --- | --- | --- |
| Three doors | over 50% | 19% |
| Hairpin | 89% | 23% |
| Drum circle | over 50% | 12% |
| Two holes | over 50% | 10% |
| Dust storm | over 50% | 27% |
| Queen's tea | over 50% | 30% |

The ten boxes of the bathroom and the attic were found with 350 random and 350 clever layouts
per box at the stored health: random ones win 0 to 1.1%, clever ones 0.9 to 20%.

| Box | random | clever |
| --- | --- | --- |
| Pipe dream | 0% | 11% |
| Slippery guests | 1.1% | 17% |
| Roly-poly | 0.9% | 11% |
| Sticky floor | 0% | 13% |
| Round the box | 0% | 17% |
| On stilts | 0.3% | 7% |
| Hot light | 0% | 20% |
| Last stop | 0% | 1% |
| The long tail | 0.9% | 7% |
| Night in the attic | 0% | 11% |

Three boxes with the surprise box and the long tail were measured again after its new rule
(500 layouts each, random / clever): Hard shell 2.4 / 15.6%, Two guests 1.2 / 10.4%, Queen's
tea 1.6 / 15.2%, The long tail 2.4 / 17.2%. The tables above show the older numbers.

What this does not prove: that the intended idea is the only way that is left. It says that a
long way and a good view for the toys are not enough.

## Visual playtest

```
tools\autoplay.cmd                 1920x1080, the whole game, screenshots in out\autoplay
tools\autoplay.cmd 1280x800        Steam Deck size
tools\autoplay.cmd 540x960         phone in portrait
tools\autoplay.cmd 1280x800 smoke  the short walk that CI runs
tools\autoplay.cmd 540x960 first   the first 15 minutes of a new player, from an empty save
tools\autoplay.cmd 1920x1080 late  wave 20 of every room: is a full rug still readable?
tools\screenshots.cmd              all three sizes into out\screens\<size>
```

`tools/autoplay.gd` is attached when the game starts with `-- --autoplay=smoke` or
`--autoplay=play`. It sends real mouse, key and gamepad events, checks what it expects
after each step and saves a PNG with `get_viewport().get_texture().get_image()` after
`RenderingServer.frame_post_draw`. It needs a real window (not `--headless`). It uses its
own settings and save files and always runs with `NO_STEAM=1`. Exit code 0 and the line
`AUTOPLAY OK` mean every step saw what it expected.

Add `-sk` to a scenario (`play-sk`) to walk it in Slovak.

- `smoke`: menu, toy shelf, settings (also in Slovak), a brick dragged with the mouse and
  turned by a tap, a brick placed with the keyboard, toys bought with the mouse, a wave,
  2x speed, a toy upgraded, the gamepad cursor, pause, back to the menu.
- `play`: smoke, then Continue from the save (bricks, toys and wave are compared), an
  unattended run that is lost, the results, stars spent on the toy shelf, the full game
  screen, a whole run won by `TdBot` at 8x speed with screenshots of the busiest moments,
  the menu after the win, the room select screen, a whole run in every other room, the statistics,
  a daily run and its results with the leaderboard, an endless and a weekly run, a puzzle
  box lost, hinted and solved, six more boxes solved, the achievements. About 15 minutes.
- `demo`: the free version from the first start to its end: what is locked, every screen that
  asks for the full game, a win with the demo toys, and what the menu offers after it.
- `looks`: every room, all 55 toy variants side by side and every bug (normal, champion,
  hurt). For a quick look while working on the art.

The bot only decides what to build in the long run; the first bricks, toys, menus and
dialogs are driven by input events like a player's.

The screenshots are for looking at. After any visible change open them and check: nothing
clipped or overlapping at 1280x800 and in portrait, focus ring visible, text readable,
bugs and toys readable against the rug. `out/` is ignored by git and by Godot.

## Performance bench

```
tools\bench.cmd 300
```

`tools/bench.gd` builds a late game maze with `TdBot` in the bathroom (42 bricks, 21 toys), keeps N bugs
alive on it, steps the sim at 2x speed and prints average, p95 and worst frame time, the
script cost per frame and `Performance` monitors. Vsync is off for the run.

Measured on 2026-12-14 with the bugs of all four rooms mixed, Windows desktop PC with a mid-range discrete GPU, Compatibility
renderer, MSAA 4x:

| Bugs | View | avg ms | p95 ms | worst ms | script ms per frame | draw calls |
| --- | --- | --- | --- | --- | --- | --- |
| 306 | 1920x1080 | 3.89 | 5.66 | 9.77 | 2.04 | 200 |
| 308 | 1920x1080 | 4.07 | 5.79 | 7.88 | 2.09 | 203 |

Other Godot processes ran on the same machine during this measurement, so a quiet PC
should be a little faster.

That is far inside the 16.6 ms budget of 60 fps on the desktop. No phone was measured:
the script cost (2.1 ms here) is the part that scales with a slower CPU, and the draw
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
