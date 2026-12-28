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

`test/balance/` (four folders, one CI job each) plays whole runs headless with `TdBot` in every room at steps 0,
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
tools\balance.cmd 32 favors step-3        every toy as the favourite of the bots (bought every second time)
tools\balance.cmd 48 cards rooms          what became of every card when the bots toss a coin: what each is worth
tools\balance.cmd 48 cards judge rooms    the bots pick with judgement: how often each is taken (also greedy, timid)
tools\balance.cmd 48 table rooms          without cards: the table as it stands
tools\balance.cmd 64 novice free rooms learning cards  a new player in rooms that were never won
tools\balance.cmd 40 rooms step-6 cards guest-weaver   every run gets this guest (locksmith, twins, lamp_moth)
tools\balance.cmd 96 bathroom mazer cards each          one line per run: hearts after every wave, and its cards
tools\balance.cmd 32 builds step-3 leaks pairs  the four builds with their kits, who got in, how often a pair happened
tools\balance.cmd 32 build-wall alone     one build that never puts a pair together: what the pair is worth
tools\balance.cmd 24 kits-soldier.top.marble.water.train.paint  a kit written out, more of them with +
tools\balance.cmd 32 night-3               the third long night: how many rooms are held
tools\balance.cmd 48 with-key rooms        a run with a keepsake (key, list, bucket, photo, marble)
tools\balance.cmd 96 stickers rooms step-4  random stickers: taken against offered and passed
tools\balance.cmd 24 maze rooms step-3       how much of the way changed from wave 10 to 20, lifts, worms
tools\balance.cmd 24 never-lifts rooms step-3  a bot that never lifts a brick (also random-lifts, ignores-worms)
tools\balance.cmd 24 still rooms step-3      nothing in the maze moves, as before 0.21.0
```

Four bots play differently: `mazer` builds the longest way and spreads toys, `focus` builds
around a few upgraded toys, `novice` looks one step ahead, saves badly and takes the first
sticker, `careless` drops bricks anywhere. Runs use at most 4 threads; every run has its own seed.

Won runs of 64 per cell on 2026-12-14, everything unlocked, seeds 1000 to 1063, in percent,
`mazer / focus`:

| Step | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Bedroom | 98 / 77 | 92 / 75 | 72 / 58 | 72 / 47 | 52 / 34 | 36 / 28 | 33 / 22 | 44 / 17 | 20 / 14 | 6 / 13 | 6 / 6 |
| Kitchen | 89 / 97 | 83 / 94 | 72 / 84 | 72 / 70 | 55 / 55 | 30 / 33 | 17 / 27 | 16 / 30 | 16 / 19 | 9 / 8 | 3 / 6 |
| Bathroom | 95 / 81 | 95 / 81 | 83 / 63 | 75 / 64 | 70 / 36 | 47 / 19 | 34 / 11 | 25 / 11 | 20 / 13 | 13 / 3 | 8 / 0 |
| Attic | 83 / 81 | 70 / 75 | 59 / 53 | 55 / 44 | 44 / 28 | 36 / 23 | 28 / 20 | 31 / 11 | 20 / 20 | 9 / 3 | 8 / 0 |
| Garden | 88 / 77 | 88 / 72 | 77 / 55 | 66 / 45 | 47 / 28 | 34 / 28 | 23 / 28 | 27 / 16 | 30 / 14 | 11 / 3 | 8 / 3 |

With 64 runs one value is good to about 6 points either way (12 in the middle of the scale), so
a step that looks easier than the one before it is mostly noise. What holds: the better bot wins
83 to 98% of the normal step and 6 to 8% of step 10 in every room, and from step 5 on the
kitchen is never easier than the bedroom (it used to be). The attic and the garden are the
hardest rooms on the normal step.

With the fuller first waves of 0.15.0 (only up to step 2), won of 64 on step 0 in
percent, the same seeds in both versions, on 2026-12-23:

| `mazer / focus`, then `novice` | Bedroom | Kitchen | Bathroom | Attic | Garden |
| --- | --- | --- | --- | --- | --- |
| 0.14.0 | 97 / 81, 34 | 92 / 84, 11 | 98 / 95, 9 | 94 / 83, 33 | 89 / 75, 22 |
| 0.15.0 | 95 / 92, 50 | 98 / 86, 22 | 97 / 89, 20 | 98 / 78, 44 | 95 / 78, 34 |

The bots never flick. Steps 3, 6 and 10 of the bedroom and step 6 of the attic gave the same numbers in
both versions (59 / 59, 41 / 41, 6 / 3 and 41 / 22 of 32 runs).

Endless, 48 runs of `mazer` / `focus` per room, cleared waves on average: bedroom 13 / 12,
kitchen 11 / 14, bathroom 12 / 13, attic 11 / 12, garden 15 / 10. The best run reached wave 26.
With the new toys one run had come to wave 29, so health after wave 10 now grows by 8% per
wave on top of the curve instead of 5%.

0.16.0, kitchen with the toys of the start (`48 kitchen mazer free`, the same for `focus`, `novice`), same
seeds as 0.15.0: lost in wave 17 went from 13 to 2 runs, 8 to 5 and 4 to 2, won from 20 to 27, 31 to 37
and 10 to 10 of 48. Step 4 is the same run for run. Endless with the cap of 1.7 times the bugs and the
turns (`8 endless rooms`, cleared waves, 0.15.0 / 0.16.0): `mazer` 13.8 / 13.6, `focus` 13.9 / 12.5. `focus`
puts coins into turns that it used to save for a new toy.

Twelve toys and joining (`12 endless rooms`, cleared waves, 0.18.0 / 0.19.0): `mazer` 13.1 / 12.5, `focus`
12.9 / 13.6. The limit takes the heap away and not the waves.

`tools\balance.cmd` gains little from its threads. Many runs are several times faster as several
processes with `threads-1` and different seeds (`seed-N`).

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
tools\road.cmd 8 each               players who follow the big card of the menu to the ending, with a timeline
tools\road.cmd 4 hours-8 one        the same on to hour eight
tools\deeds.cmd 24 kitchen          does every deed force another maze? Its way against the usual one
```

The numbers of the last two stand in [road.md](road.md).

`tools/career.gd` gives `novice` a fresh profile, lets it play, spends the stars on the shelf
like a player would and repeats until the first win. Measured on 2026-12-14, 64 careers per
room, every career starts in that room with nothing unlocked:

| | Won the first run | By run 3 | Median | 80% by |
| --- | --- | --- | --- | --- |
| Bedroom | 28% | 70% | run 2 | run 5 |
| Kitchen | 19% | 52% | run 3 | run 5 |
| Bathroom | 25% | 83% | run 2 | run 3 |
| Attic | 45% | 77% | run 2 | run 4 |
| Garden | 30% | 81% | run 2 | run 3 |

With 0.15.0, 48 careers in the bedroom: 42% won the first run (23% with 0.14.0 on the same seeds), the
median is run 2 (was run 3), 80% have won by run 4 in both, after 32 minutes of waves (was 35).

The kitchen is the steepest one for a new player: snails and fruit flies ask for the right
toys early.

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

The fifteen boxes of the last round, 200 random and 200 clever layouts at the
stored health:

| Box | random | clever |
| --- | --- | --- |
| Sisters | 0.0% | 5.0% |
| Dinner time | 0.0% | 0.0% |
| Undercoat | 0.5% | 10.5% |
| Thinner | 0.0% | 9.5% |
| Half a portion | 0.5% | 13.5% |
| Two addresses | 3.0% | 14.5% |
| The fork | 1.0% | 14.5% |
| Cocoon | 0.5% | 5.0% |
| Butterfly net | 1.0% | 11.0% |
| Once more, please | 0.0% | 3.0% |
| Wet rails | 1.5% | 14.0% |
| Short lunch break | 3.0% | 7.0% |
| Slow delivery | 0.0% | 3.5% |
| The kick | 2.5% | 17.5% |
| Good night, garden | 0.0% | 17.5% |

In all of them the longest random way that uses every brick and toy is stored as the naive
layout, and it loses.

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
tools\autoplay.cmd 1280x800 release  the release checklist: settings, credits, demo end, a boss wave, endless results
tools\autoplay.cmd 540x960 touch   fingers only: drag, turn, undo, toys, sell, a wave, the pause
tools\autoplay.cmd 1920x1080 gallery  21 fixed moments for before and after pictures
tools\autoplay.cmd 1920x1080 galleryrooms  only the ten moments in the rooms
tools\autoplay.cmd 390x844 gallerylife     every room with all toys: wave 1, offers, a fight, its loss; a boss and a win
tools\autoplay.cmd 390x844 gallerycrowd    every bug in its thickest wave: can it be told apart?
tools\autoplay.cmd 390x844 heaps           the thickest piles before wave 20 in every room: is each bug to be seen?
tools\autoplay.cmd 390x844 cards           the card of a toy by finger, mouse and pad (also cards-sk)
tools\autoplay.cmd 390x844 evening         the two cards before a wave: dealt, pushed aside, picked (also evening-sk)
tools\autoplay.cmd 390x844 cardpages-sk    the eight special cards as pages, and the shut hole (also without -sk)
tools\autoplay.cmd 390x844 kit-sk          the page of the six toys, the tray after it, the page of the pairs
tools\autoplay.cmd 1920x1080 together      every pair at work, in steps (together_POT only one)
tools\autoplay.cmd 1920x1080 filmtogether  the same without stops, for a film
tools\autoplay.cmd 1920x1080 acts          every special card and guest: the build phase and three moments of its wave
tools\autoplay.cmd 1280x800 film          60 frames of a heavy wave in a row: does the picture stand still?
tools\autoplay.cmd 1920x1080 maze       lifts by mouse, finger and pad, the woodworm, the move of every quiet room
tools\autoplay.cmd 1920x1080 story      whatever the big card says, from the first launch to the ending
tools\autoplay.cmd 390x844 road         the toy after a run, the goals of the menu, promises, the short night
tools\autoplay.cmd 1920x1080 night      a long night: the page, the suitcase, the packed toys, the saved run, the end
tools\autoplay.cmd 1920x1080 modes      the second half of play: daily, endless and weekly run, every puzzle box
tools\autoplay.cmd 1920x1080 filmlong    the start, the middle and the end of a heavy wave in two rooms, at 1x and 3x
tools\autoplay.cmd 1280x800 padwin  a gamepad only, from the menu to a won run
tools\autoplay.cmd 540x960 moments-still  any walk with reduced motion (also together with -sk)
tools\autoplay.cmd 1280x800 pad    a gamepad only: every menu page, a run, pause, results
tools\screenshots.cmd              all three sizes into out\screens\<size>
```

`tools/autoplay.gd` is attached when the game starts with `-- --autoplay=smoke` or
`--autoplay=play`. It sends real mouse, key and gamepad events, checks what it expects
after each step and saves a PNG with `get_viewport().get_texture().get_image()` after
`RenderingServer.frame_post_draw`. It needs a real window (not `--headless`). It uses its
own settings and save files and always runs with `NO_STEAM=1`. Exit code 0 and the line
`AUTOPLAY OK` mean every step saw what it expected.

Add `-sk` to a scenario (`play-sk`) to walk it in Slovak. In Slovak every picture also prints
`TEXT OVERFLOW <picture>: <node> '<text>'` for each button or one-line label on show whose text
is wider than its box, so cut text is found by numbers as well as by eye.

- `grey` (`tools/playtest_grey.gd`): wave 9 with a full maze in every room, once in color and once in grey. It prints how
  many pixels of bugs are within 8% of the lightness of what is behind them and fails above 28%, the most that was measured (35% before 0.26.0, which could not fail).
  Only bodies count: no shadow, and no hair or leg thinner than five pixels. In 0.24.0 between 17 and 27%
  were hard to see, by room and at both sizes, and 0.23.0 measured the same way has 17 to 28%: the darker bugs and pale
  lines of 0.24.0 are a matter of taste and did not move this number.
- `heaps` (`tools/playtest_heaps.gd`): the worst ticks of waves 10, 12, 14 and 17 with a kit of six in every room. It paints the
  bodies alone to know exactly which pixels are bug, and fails when 12% or more of a body lie within 8% of the
  lightness of what is behind it. This is not the measure of `grey`: that one also counts floor beside a
  bug whose shadow changed, so its numbers are higher for the same picture.
- `tools/quiet.gd -- [runs] [call]` (headless) plays whole runs and prints the longest stretches of a wave in which nothing
  falls, at its start, middle and end; with `call` the player calls the bugs as soon as they may.
  On 0.30.0 (8 runs a room, 867 waves): nothing over 12 s at the start or in the middle of any wave (longest 9.0 and 6.5 s). At the
  end, waves of a boss included: bedroom 0, kitchen 2, bathroom 0, attic 2, garden 1, cellar 4; most are a boss this bot leaves alone.
- The walks `gallery`, `galleryrooms`, `gallerylife`, `gallerycrowd`, `late` and `grey` take the kit of six that lies there, so
  their pictures show what a run looks like. `first` stops with a failure when a page stays open before a wave.
- `touch` (`tools/playtest_hands.gd`): screen touch and drag events only, in portrait. A grey
  disc in the pictures is the finger (about 10 mm on a phone). It drags bricks from the tray to
  a goal cell the way a player aims the ghost, checks that no cell of the held piece is under
  the finger, turns the ghost by a tap, moves it by a tap, places, undoes, asks what the next
  bug does, buys a toy, slips with a toy in hand, opens a toy, taps Sell once, starts a wave
  and pauses. Run it in `540x960` and as a tall phone in `540x1200` (1080x2400 at half size).
- `pad`: gamepad buttons only, at 1280x800 (set `SteamDeck=1` for the labels of the Deck).
  Walks the focus with the d-pad to every menu page and back, the settings down to the credits,
  the quit dialog, a puzzle box (hint, a failed try), then plays a brick, a toy, the rug cursor, a
  wave, the pause with its restart dialog and settings, the sticker choice, the results and the
  statistics. After every step it fails if nothing has the focus (and the cursor is not on the
  rug) or the focus sits on a hidden control.

- `smoke`: menu, toy shelf, settings (also in Slovak), a brick dragged with the mouse and
  turned by a tap, a brick placed with the keyboard, toys bought with the mouse, a wave,
  2x speed, a toy upgraded, the gamepad cursor, pause, back to the menu.
- `play`: smoke, then Continue from the save (bricks, toys and wave are compared), an
  unattended run that is lost, the results, stars spent on the toy shelf, the full game
  screen, a whole run won by `TdBot` at 8x speed with screenshots of the busiest moments,
  the menu after the win, the room select screen, a whole run in every other room, the statistics,
  a daily run and its results with the leaderboard, an endless and a weekly run, a puzzle
  box lost, hinted and solved, nine more boxes solved, the achievements. In the garden the bot
  has to win, so that the ending is seen. About 15 minutes.
- `demo`: the free version from the first start to its end: what is locked, every screen that
  asks for the full game, a win with the demo toys, and what the menu offers after it.
- `looks`: every room, all 70 toy variants side by side and every bug (normal, champion,
  hurt). For a quick look while working on the art.

- `story`: one save from the first launch through all rooms, each until it is won, to the ending and
  then an endless run past wave 28. The bots play it at triple speed. The lives of the
  endless run are held up until wave 28, because no bot gets that far alone. About an hour.
- `gallery`: the menu, its pages, the first build phase and every room built and at its busiest
  (`tools/playtest_gallery.gd`). Fixed seeds and a fixed frame time, so that pictures of two
  versions show the same moment.
- `padwin`: a bot plans every build phase on a copy of the run, the d-pad, A, B and X do the same
  on the real one and both must be equal after it (`tools/playtest_pad_win.gd`). It reads a bug
  and a sticker on the way and expects a win.
- `touch` sends a mouse motion between finger down and finger up. Windows does that for a resting
  pointer, and a tap on a button was lost now and then because of it.
- Every walk lets the real mouse through its window (`WINDOW_FLAG_MOUSE_PASSTHROUGH`). The pointer of
  the person at the PC could move over the window between the press and the release of a click of the
  walk, and that click was lost.

The bot only decides what to build in the long run; the first bricks, toys, menus and
dialogs are driven by input events like a player's.

The screenshots are for looking at. After any visible change open them and check: nothing
clipped or overlapping at 1280x800 and in portrait, focus ring visible, text readable,
bugs and toys readable against the rug. `out/` is ignored by git and by Godot.

## Sounds by numbers

```
godot --headless --path . -- --sfx-probe
```

`tools/sfx_probe.gd` prints peak, clipped samples, length and the last sample of every sound,
then mixes three busy moments offline the way the game plays them (the gate of `SfxGate`, eight
players that take a free one first and never cut a moment; since 0.16.0 fourteen): 50 pops in one tick after a
firecracker, 50 pops over a second at 3x with eight toys firing, a boss popping among 20 bugs
before the wave is cleared. It prints starts, refused sounds, the most starts in 100 ms, the peak
of the mix and the sounds cut off early. On 2026-12-19 (0.9.4): loudest sound 0.74, mix peaks
0.50 / 0.56 / 0.58, nothing over the -1 dB limiter, at most 5 starts per 100 ms, nothing cut off
(before the gate: 14 starts per 100 ms and 55 sounds cut off, the boss pop among them).

What crackled in late fights was not in these numbers: a sound of the fight that took the player of
another one cut it off in the middle of its wave, which is a click. Since 0.16.0 `SfxGate.pick` gives
sounds of the fight only a free player and leaves them out when there is none, the crowd plays 11 dB
lower and the output buffer is 40 ms, so that a busy PC does not run it dry.

## Pace of the first run

```
godot --headless --path . -s res://tools/pace.gd -- 16 bedroom
```

Novice runs on a fresh profile, seconds at 1x per wave: length, time to the first pop and the
longest stretch without a pop. Bedroom, 2026-12-19: waves 1 to 4 last 12 to 15 s with the first
pop after 5 to 8 s; waves 9 and 10 last 41 and 55 s. With 0.15.0 wave 1 still lasts 12.5 s with more
than half as many ants again, the first pop comes after 5.7 s and wave 10 lasts 45 s.

`tools/timeline.gd` prints for the first run through every room at which minute a bug, a load, a rule, a card or a move
of the room is new, and fails when nothing is for 10 minutes (`-- 32 still`: as before 0.21.0):

```
godot --headless --path . -s res://tools/timeline.gd -- 32
```

Longest stretch on 2026-12-24 with 32 s to build a wave: bedroom 3.7 min, kitchen 3.8, bathroom 4.7, attic 2.7,
garden 4.5. In 0.19.0 it was 18.5, 5.6, 11.1, 8.9 and 3.8.

## Performance bench

```
tools\bench.cmd 300
```

Measured for 0.31.0 on 2026-12-28 under the same guard, three rounds in turn, 0.30.0 / 0.31.0: High avg 2.93 / 2.88 ms, phone settings
4.51 / 4.56, the sim in it 0.87 / 0.93.

Measured for 0.25.0 on 2026-12-27 with a guard that keeps Godot on 8 of 16 threads, two rounds in turn, 0.24.0 / 0.25.0:
High avg 2.15 / 2.17 ms, p95 2.86 / 3.00; phone settings avg 3.23 / 3.25, p95 4.26 / 4.04. With phone settings the sim costs
0.17 ms more in a frame (0.61 / 0.78). From the start of the exe to three drawn frames of the menu and out again (median of five warm starts):
3.9 s in 0.23.0, 3.9 in 0.24.0, 4.0 in 0.25.0.
One hour of play (`tools\autoplay.cmd 1280x800 hour`, 61 minutes in all rooms with every wave drawn): 206.8 MB after 22
minutes, 207.1 MB after 61, no orphans, the same nodes.

`tools/bench.gd` builds a late game maze with `TdBot` in the bathroom (42 bricks, 21 toys), keeps N bugs
alive on it, steps the sim at 2x speed and prints average, p95 and worst frame time, the
script cost per frame and `Performance` monitors. Vsync is off for the run.

Measured on 2026-12-14 with the bugs of all rooms mixed and the new toys on the bricks, Windows
desktop PC with a mid-range discrete GPU, Compatibility renderer, MSAA 4x:

| Bugs | View | avg ms | p95 ms | worst ms | script ms per frame | draw calls |
| --- | --- | --- | --- | --- | --- | --- |
| 304 | 1920x1080 | 2.57 | 3.57 | 6.97 | 1.55 | 230 |

Nothing else ran on the machine. The run before, with other Godot processes at work, showed
3.89 ms.

That is far inside the 16.6 ms budget of 60 fps on the desktop. No phone was measured:
the script cost (1.6 ms here) is the part that scales with a slower CPU, and the draw
call count does not grow with the number of bugs. Measure on a real phone before release.

On 2026-12-15 for 0.9.1 (new effects, vignette, shadows under shots), same PC with other
agents' processes running, before / after: desktop 4.18 / 4.31 ms average, p95 5.95 / 6.07,
script 2.50 / 2.57 ms; phone profile 5.75 / 5.60 ms busy per 16.7 ms frame (34%), 226 / 231
draw calls.

On 2026-12-15 for 0.9.2 (room dressing, paper confetti), 0.9.1 / 0.9.2 on the same PC with
other agents' processes running: desktop 3.77 / 3.10 ms average, p95 5.77 / 4.44; phone
profile 6.64 / 6.05 ms busy per 16.7 ms frame, 229 / 232 draw calls (desktop 224 / 240).

On 2026-12-15 for 0.9.3 (entry markers, wave bar, portrait dressing), 0.9.2 / 0.9.3 on the same
PC with other agents' processes running: desktop 4.56 / 3.21 ms average, p95 6.44 / 4.51; phone
profile 5.56 / 4.98 ms busy per 16.7 ms frame, 224 / 229 draw calls (desktop 234 / 242).

On 2026-12-19 for 0.9.4 (pop pools, door, portrait strip), 0.9.3 / 0.9.4 on the same PC with
other agents' processes running: desktop 3.23 / 3.36 ms average, p95 4.73 / 5.14; phone profile
4.28 / 4.28 ms busy per 16.7 ms frame, 229 / 231 draw calls (desktop 244 / 239).

On 2026-12-19 for 0.9.5 (wrapping stickers, pause line, demo end pictures), 0.9.4 / 0.9.5 on the
same PC with other agents' processes running, two runs each: desktop 2.90, 2.82 / 2.79, 2.86 ms
average, p95 4.29, 4.02 / 4.02, 4.12; phone profile 3.85 / 3.93 ms busy per 16.7 ms frame,
231 / 230 draw calls (desktop 238 / 240). A first pair gave 2.65 / 3.25 on the desktop; the
repeat in the other order showed it was the load of the PC.

On 2026-12-22 for 0.9.7 (input audit, Slovak), 0.9.6 / 0.9.7 on the same PC with other agents'
processes running, two runs each in turns: desktop 3.60, 3.09 / 3.16, 3.62 ms average, p95 5.59,
4.44 / 4.52, 5.66; phone profile 4.65, 4.54 / 4.23, 4.76 ms busy per 16.7 ms frame, 231 / 231
draw calls. The two versions differ less than two runs of the same one.

On 2026-12-22 for 0.10.0 (the visual round), 0.9.7 / 0.10.0 on the same PC with other agents'
processes running, three runs each in turns: desktop 3.20, 3.32, 3.52 / 4.12, 3.95, 4.62 ms
average, p95 4.39, 4.93, 5.16 / 6.04, 5.80, 6.57, 233 to 244 / 330 to 349 draw calls. Phone
profile (without glow and lens blur), two runs each at different times: 4.23, 4.25 / 5.13, 5.08 ms
busy per 16.7 ms frame, p95 of the frame 17.6 / 18.1, 230 to 238 / 329 draw calls.

On 2026-12-22 for 0.11.0 (the room behind the rug, moments), same PC with other agents' processes
running, three runs of each profile: desktop 3.59, 3.46, 3.51 ms average, p95 4.74, 4.56, 4.66,
338 to 344 draw calls; phone profile 4.38, 4.42, 4.24 ms busy per 60 fps frame, and now without
the cap 4.82, 4.85, 4.75 ms average, p95 5.94, 5.75, 5.86, 361 draw calls. An hour earlier, with
more going on, the desktop gave 4.13 and 4.02 ms.

On 2026-12-22 for 0.12.0 (the portrait round), 0.11.0 / 0.12.0 in turns, three rounds, uncapped,
on a busy PC (34 to 74% CPU load at the start of a run, 6 to 10 Godot processes of other agents):

| Profile | Average ms | p95 ms | Worst frame ms | Draw calls |
|---|---|---|---|---|
| desktop 0.11.0 | 4.09, 3.95, 5.37 | 5.56, 5.26, 8.01 | 14.1, 9.4, 15.4 | 344 to 358 |
| desktop 0.12.0 | 3.68, 3.94, 3.74 | 5.73, 6.15, 5.73 | 11.3, 10.3, 9.7 | 313 to 319 |
| phone 0.11.0 | 5.79, 5.52, 5.75 | 7.60, 7.45, 7.69 | 18.4, 12.4, 16.4 | 361 |
| phone 0.12.0 | 4.64, 5.37, 4.75 | 6.36, 7.19, 6.40 | 11.5, 14.0, 11.4 | 348 |

One phone round of 0.12.0 is over the goal of 5 ms, the mean of the three is 4.92. The gain comes
from `EnemyLayer.update`, which took 1.6 ms for 332 bugs and takes 0.86 since it reads the arrays of
the sim through local names.

On 2026-12-22 for 0.13.0 (the clarity round), 0.12.0 / 0.13.0 in turns, three rounds, uncapped,
on a busy PC (18 to 57% CPU load at the start of a run, 2 to 4 Godot processes of other agents):

| Profile | Average ms | p95 ms | Worst frame ms | Draw calls |
|---|---|---|---|---|
| desktop 0.12.0 | 3.36, 2.71, 3.62 | 4.97, 3.86, 5.49 | 9.5, 8.1, 12.8 | 309 to 326 |
| desktop 0.13.0 | 2.52, 2.89, 3.45 | 3.52, 4.03, 4.98 | 5.0, 9.2, 10.5 | 309 to 339 |
| phone 0.12.0 | 4.72, 4.55, 5.88 | 6.39, 5.98, 7.79 | 11.6, 13.9, 13.6 | 348 |
| phone 0.13.0 | 3.62, 4.12, 4.59 | 4.70, 5.76, 5.89 | 10.2, 11.1, 13.9 | 347 |

All three phone rounds are under the goal of 5 ms. An hour earlier, with more going on, three rounds
of the same code gave 4.28, 5.41 and 4.53, and 0.12.0 gave 5.13, 4.84 and 5.11: a busy PC can still
push one round over. The gain comes from the loops of the sim, which read their arrays through local
names, and from toys and bugs that are posed every other frame. Fifteen seeded runs (five rooms,
three bots, up to wave 20) gave the same places, health, coins and events in both versions.

On 2026-12-22 for 0.14.0 (calm and names), 0.13.0 / 0.14.0 in turns, ten rounds, uncapped, on a very
busy PC (18 to 100% CPU load at the start of a run, 4 to 16 Godot processes of other agents):

| Profile | Average ms, ten rounds | Median | p95 ms, median | Worst frame ms, median and most | Draw calls |
|---|---|---|---|---|---|
| desktop 0.13.0 | 3.50, 3.87, 4.05, 4.54, 4.38, 3.41, 3.48, 2.84, 8.30, 4.12 | 3.96 | 5.71 | 12.2, 28.0 | 304 to 341 |
| desktop 0.14.0 | 4.10, 3.65, 7.43, 4.67, 3.34, 3.19, 5.79, 3.77, 3.88, 3.81 | 3.84 | 5.86 | 8.9, 23.2 | 317 to 347 |
| phone 0.13.0 | 5.64, 6.31, 8.08, 6.98, 6.78, 5.02, 5.18, 7.45, 5.55, 5.99 | 6.15 | 8.00 | 17.3, 26.6 | 345 to 347 |
| phone 0.14.0 | 5.85, 5.66, 5.73, 6.06, 5.48, 4.72, 5.18, 5.10, 8.47, 5.04 | 5.57 | 7.14 | 15.4, 30.0 | 338 to 340 |

Only one of the ten phone rounds is under the goal of 5 ms: the goal is not met on a PC this busy, and
0.13.0 did not meet it in any round of the same hours. The new version is not slower than the old one.
`EnemyLayer.update` is the largest part of the view with 1.1 ms for 332 bugs. Fifteen seeded runs (five
rooms, three bots, 20 waves) gave the same places, health, coins and events in both versions.

On 2026-12-23 for 0.15.0 (first waves, gangs, batches), 0.14.0 / 0.15.0 in turns, eight rounds, uncapped,
on a PC with nothing to spare (100% CPU load in nearly every round, up to 44 Godot processes of other agents):

| Profile | Average ms, median of 8 | p95 ms | Scripts ms per frame | Worst frame ms, median and most | Draw calls |
|---|---|---|---|---|---|
| desktop 0.14.0 | 5.96 | 8.42 | 2.54 | 32.4, 35.9 | 321 to 337 |
| desktop 0.15.0 | 5.69 | 8.13 | 1.90 | 31.9, 47.5 | 296 to 308 |
| phone 0.14.0 | 7.60 | 9.61 | 4.07 | 32.1, 41.0 | 338 to 339 |
| phone 0.15.0 | 7.39 | 9.41 | 3.65 | 34.3, 62.4 | 291 to 292 |

Compare the rows of one profile, not these numbers with those of a quieter day above. The scripts take
less and there are fewer draw calls, the whole frame gains little while the CPU is full, and the worst
frame is no better. In the worst frames of separate runs the sim took at most 2.9 ms and the view 1.1:
the rest is outside our scripts, most likely waiting for a core. The goal of 5 ms on the phone profile was
not met in this hour by either version. Headless, 300 bugs: a step of the sim 1.10 ms before and 0.86 now,
the bug layer 1.19 and 1.10 at 60 fps.

On 2026-12-23 for 0.16.0 (night look, `FirstDraw`), 0.15.0 / 0.16.0 in turns, three rounds, uncapped, PC
load 11 to 44%, 14 to 16 Godot processes. All of them were held to 8 of 16 threads at a low priority, so
compare the rows of one profile and not these numbers with others:

| Profile | Average ms, median of 3 | p95 ms | Worst frame ms, median and most | Draw calls |
|---|---|---|---|---|
| desktop 0.15.0 | 4.73 | 6.84 | 31.6, 34.1 | 293 to 308 |
| desktop 0.16.0 | 4.15 | 6.40 | 8.0, 9.2 | 276 to 283 |
| phone 0.15.0 | 6.46 | 8.40 | 31.5, 31.6 | 292 |
| phone 0.16.0 | 6.33 | 8.22 | 9.9, 10.2 | 279 |

The bench now takes its four worst frames apart (sim, view, draw, gpu, everything else). The frames of 14
to 34 ms were all "else" and always the same ones: the first alarm ring, marble, paper scrap and digit,
whose shaders the driver compiled right then. `FirstDraw` draws them once while the room opens. The goal
of 5 ms on the phone profile was not met in that hour: sim and view scripts alone took 3.4 ms of it.

On the evening of 2026-12-23 for 0.17.0, 0.16.0 / 0.17.0 in turns, three rounds, uncapped, PC load 7 to 50%,
4 Godot processes, both held to 8 of 16 threads at a low priority. The PC was much less busy than before, so
0.16.0 itself is faster here than in the table above:

| Profile | Average ms, median of 3 | p95 ms | Worst frame ms, median and most |
|---|---|---|---|
| desktop 0.16.0 | 3.78 | 5.37 | 6.4, 7.4 |
| desktop 0.17.0 | 3.70 | 5.15 | 6.5, 7.1 |
| phone 0.16.0 | 3.49 | 4.95 | 7.0, 7.1 |
| phone 0.17.0 | 3.35 | 4.54 | 6.3, 8.4 |

On this PC the phone profile is under 5 ms and no frame is near 25 ms. A real phone was not measured.

In the night of 2026-12-24 for 0.18.0, 0.17.0 / 0.18.0 in turns, six rounds, uncapped, PC load 6 to 48%, up to 4
other Godot processes, both held to 8 of 16 threads at a low priority:

| Profile | Average ms, median of 6 | p95 ms | Worst frame ms, median and most |
|---|---|---|---|
| desktop 0.17.0 | 2.18 | 3.04 | 5.0, 8.2 |
| desktop 0.18.0 | 2.32 | 3.43 | 6.2, 8.6 |
| phone 0.17.0 | 3.40 | 4.73 | 5.9, 7.6 |
| phone 0.18.0 | 3.24 | 4.15 | 6.3, 8.1 |

On the desktop 0.18.0 was the slower one in five of six rounds, by about 0.1 ms.

That was looked for on 2026-12-24 for 0.19.0. Four rounds of 0.17.0, 0.18.0 and 0.18.0 with one change taken back
each (the edge of light, the bricks, the tiles under the toys, what is sent to the shaders): 0.18.0 was as fast as
0.17.0 or faster in every round (2.25, 2.27, 2.36, 3.83 against 2.28, 2.55, 3.14, 3.82 ms), and no version without
one of the changes was faster than 0.18.0 whole. In the six rounds above 0.17.0 always ran first; now the order
turns every round. The new line "BENCH median ms" splits a frame into sim, view, draw and GPU: when other programs
work, view and draw take up to 1.8 times as long and the GPU time stays the same (1.75 ms), so differences of a tenth
of a millisecond are the PC and not the game. Two small savings stayed in: the tiles cast no shadow, and the calm of
a wave is sent to the shaders only when it changes.

The same morning, 0.18.0 / 0.19.0, six rounds with the order turning, uncapped, PC load 1 to 32%, one other Godot
process, both held to 8 of 16 threads at a low priority:

| Profile | Average ms, median of 6 | p95 ms | Worst frame ms, median and most |
|---|---|---|---|
| desktop 0.18.0 | 2.31 | 3.17 | 4.6, 8.6 |
| desktop 0.19.0 | 2.30 | 3.16 | 4.6, 5.1 |
| phone 0.18.0 | 3.55 | 4.92 | 6.6, 9.2 |
| phone 0.19.0 | 3.50 | 4.87 | 6.4, 7.1 |

`tools\bench.cmd 300 phone` runs the phone profile: portrait window, MSAA 2x and in every frame
the work of a frame at 60 fps. Since 0.11.0 without the cap: with it every frame lasted 16.7 ms
and p95 said nothing. It prints the busy time per frame (script plus GPU render) and its
share of the frame. On 2026-12-15, same PC with other agents' processes running: 332 bugs,
6.7 ms busy per 16.7 ms frame (40%), p95 18.4 ms, 231 draw calls; the desktop profile
uncapped gave 4.1 ms average (245 fps). A phone CPU three times slower would still fit the
60 fps budget with the busy share under the frame time; the battery saver halves it to 30.

Bot study of 2026-12-15 (`favors step-3`, 32 runs per bot in the bedroom, won `mazer /
focus` in percent with the toy bought every second time): the plane 72 / 66, the water
pistol 22 / 75, the soldier 31 / 72, the frog 50 / 63, the magnifier 41 / 47, the marble
cannon 0 / 19 and the spinning top 25 / 16 at the bottom. The marble cannon and the top got
more damage (the marble A variants by about a fifth, the top base and range); after it the
marble gives 16 / 38 and the top 31 / 19, the plain run stays 98 / 71. Bigger numbers alone did not
make the top a pick, so it got its own job: its hits go through armor and bugs in its whirl
wobble at 75% speed (`TdAreas.grind`), and the bots now want it against armored waves. With
that the top as favourite gives `focus` 69% in the kitchen (the soldier 69%), 13% in the
attic (was 0, flyers), 31 / 22 in the bedroom; without a favourite the bots buy it (30
upgraded tops in 32 kitchen runs) and the plain bedroom run rose to 98 / 81.

Sticker study of 2026-12-15 (0.9.1). With `stickers` the bots pick at random, and the tool
compares the runs that took a sticker with the runs that were offered it and took another
one: both reached the same wave, so the difference is what the sticker did (a randomized
test, printed with two standard errors). `128 stickers rooms step-4` (1280 runs, 75 to 230
picks of each sticker) found two stickers always worth it, fly paper +27 points of won runs
(+-8) and the album +23 (+-9), and ten that lost against the other offers by 9 to 19 points:
slingshot -19, jam jar -13, shiny stud -12, big marbles -12, skirting board -11, moving box
-11, twins -10, price tag -10, green crayon -10, ball of wool -9. Fly paper now slows flyers
by 15% (was 30), the album gives 3% per kind (was 4), the slingshot doubles (was +50%), the
jam jar fires on every 3rd pop (was 4th), shiny stud 120% (was 80%), big marbles 60% wider
(was 40%), skirting 60% (was 45%), twins 35% (was 25%), wool doubles (was +75%), the green
crayon keeps 65% of the speed (was 75%). `96 stickers rooms step-4` after it: fly paper +20
(+-10), album +16 (+-11), the weakest -11 to -16, everything else inside +-11, which is the
noise of this sample. The moving box and the price tag need a player who sells and plans
purchases; the bots do neither, so their numbers say little.

Toys per room (`48 toys rooms step-3`): the spinning top was the one toy that cost the bots
in the bedroom when they favoured it (`64 favor-top step-3 bedroom`: 34 / 23 won against 69 /
52 without a favourite). The bedroom sends many wasps and the top could not touch them. Its
whirl now also catches low flyers at half strength (no wobble); the same study gives 45 / 44
in the bedroom and 56 / 23 in the attic (was 13). A wider base reach was tried and dropped:
it did not help the bedroom and made the top the best pick in the kitchen (77%).

0.9.2: the bedroom losses of the spreading bot with the top were wasps in waves 9, 12, 13
and 17. The whirl now catches low flyers at 75% and the bot places a top where the straight
lines from the doors to the toy box run in their last third when flyers come in the next
three waves (`TdBot.BOX_GUARD`). `64 favor-top step-3`, mazer / focus: bedroom 53 / 52 (was
45 / 44), kitchen 75 / 81, bathroom 89 / 84, attic 78 / 45, garden 28 / 28. Full strength on
flyers gave the attic 86% and was dropped. Upgrading by reach was tried and dropped (41%).
The puzzle boxes with a top (`puzzle_lab -- 400 check`) keep their health; fly_swarm got
easier for clever layouts (61 to 68.5%) and stays inside the limits.

Sticker study for 0.9.2 (`128 stickers rooms step-4`, 1280 runs): the slingshot now also
hits the other big bugs 50% harder (-16 to -1 +-9), the snowball grows 1% per pop up to 35%
(was 0.4% up to 40%; -16 to +4 +-9). Fly paper +14 and the album +11 (+-9) are no longer
the top, the yellow crayon +14 and the blanket +14 sit beside them: nothing was trimmed.
The weakest are now the skirting board -13, twins -10, the moving box -10 and the red
crayon -10, all at the edge of the noise.

For 0.21.0, 0.20.0 / 0.21.0 on 2026-12-24 and 25, two rounds, 4 to 7 other Godot processes, both held to 8 of 16 threads
at a low priority, median ms of a frame: desktop 3.75 / 3.91 and 2.60 / 2.45, phone 5.99 / 5.90 and 3.96 / 3.55. No
difference beside the noise of a busy PC.

For 0.22.0, 0.21.0 / 0.22.0 on 2026-12-27, two rounds, the same limits, median ms of a frame: desktop 2.02 / 1.99 and
2.02 / 2.04, phone 2.99 / 3.11 and 3.09 / 3.28.

For 0.23.0, 0.22.0 / 0.23.0 the same day, three rounds in turns, average ms of a frame, the middle round: desktop 2.65 / 2.53,
phone 5.48 / 3.76; worst frame 7.7 / 6.6 and 10.4 / 8.6. Other programs were at work, so the two are equal.

## The finished exe

`tools\export.cmd` starts the exported Windows file headless for 300 frames with an empty save folder of its own
(`build\first_run`) and fails when it does not end with 0. This is not the same as starting the pck with the editor:
before 0.18.0 was pushed one script read a property of a run that was not there yet. The editor wrote an error
line and went on, the release build ended at once with an access violation, in front of the menu.

A release build ignores `-s`. To drive it, copy it beside an `override.cfg` with `[autoload]` and
`Probe="*<path to a script>"`, and point `APPDATA` to an empty folder, so that no real save is touched. This was done
on 2026-12-24 for 0.18.0, with the events that a gamepad sends (`InputEventJoypadButton`,
`InputEventJoypadMotion`) and with saves in the folder before the start:

| | What the exported exe did |
| --- | --- |
| gamepad | stick and d-pad move the focus, A starts, takes and places a brick, X turns it, Start pauses, B goes on |
| window minimized in a wave (by a call, not by the keys of a person) | pauses at once, no tick goes by, waits after the return until A is pressed |
| saves of 0.15.0 and 0.17.0 with a run in wave 9 | the run goes on with 13 toys and 36 bricks |
| saves of version 1 and 4 | converted, stars and rooms kept |
| cut in half, with a backup beside it | restored from the backup, the player is told |
| cut in half, noise, empty, no backup | starts afresh, the old file is kept as `save.json.corrupt`, the player is told |
| a save of a later version | starts afresh, kept as `save.json.newer`, the player is told that it is newer, not damaged |

## CI

`.github/workflows/ci.yml` on every push to `main` and every pull request (Ubuntu,
`chickensoft-games/setup-godot@v2`, Godot 4.7.2 without .NET, export templates included):

1. `gdformat --check`, `gdlint`
2. import, type check, all tests headless, coverage report
3. export Windows and Linux (full and demo), start the Linux build headless for 120 frames
4. upload test reports and builds as artifacts

A second job runs the autoplay smoke walk under `xvfb` at 1280x800 and uploads the screenshots.
It uses software rendering and is marked `continue-on-error`: it informs, it does not block.

## A picture that is not whole proves nothing

A window that does not fit on the monitor is cut without a word: 1080x1920 was 1080x1061 on a full HD screen, and
the kit page was never seen upright. Since 0.27.0 every walk gets `--size=WxH` beside `--resolution` (`autoplay.cmd` and
CI do it) and fails when a picture has another size, or when nobody said which. Phone pictures: 540x960 or 390x844.

`tools\autoplay.cmd 1280x800 second` shows what comes after the ending: the rooms page, the cellar with its water from
each side, all late bugs in a row and the second bosses (`secondcellar` and `secondbugs` do one half each).
`secondlook` takes the water in all its states and measures its price, `secondfaces` puts the late bugs, guests and second
bosses on one sheet, close. `secondmoments` shows every boss in its moment and on its back (docs/bosses.md).
`tools/bosses.gd -- [runs]` (headless) plays every boss with and without a hand and prints the longest quiet stretch.
`tools\balance.cmd 12 rooms late second` plays the rooms with all of them.
`tools/whims.gd -- [runs]` (headless) measures the whims of the house (docs/late-game.md), and the walk `whims` shows them.
