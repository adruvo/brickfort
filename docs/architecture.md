# Architecture

Brickfort is a maze-building tower defense in a toy room (design: `docs/gdd.md`).
Godot 4.7.2 (standard build), GDScript only, statically typed everywhere. The game part
is described in the section "Brickfort" at the end of this page. This template is
the starting point for several small commercial games, so the rules below are about keeping
game rules testable and keeping store and platform code out of the game.

## Layers

```
src/core/       Helpers without game rules: dice (SimRng), saved numbers (SimJson), juice, hit-stop,
                input glyphs, procedural sounds, the gate of the fight sounds, dev tool hook.
src/data/       Tables: toys, bugs, rooms, waves, stickers, boxes, words of the keys. No run, no save.
src/sim/        The rules of a run. RefCounted only. No Node, no singletons, no engine time.
src/profile/    The player between two runs: the save and its migrations, unlocks, the road, the next
                step, how a run is set up (RunStart) and booked (RunBook).
src/platform/   PlatformBackend interface, NullBackend (local), SteamBackend (GodotSteam adapter).
src/store/      Entitlements and the IapBackend interface (NullIap, PlatformInventoryIap, PlayBillingIap).
src/autoload/   Thin singletons that connect the layers to the engine.
src/ui/         Theme, screens and widgets.
src/game/       The game view. Reads input, steps the sim, draws, adds juice.
```

Allowed direction of dependencies: `core` < `data` < `sim` < `profile` < everything else. A file
knows only its own layer and the ones before it; `test/unit/layer_test.gd` reads every file and
fails when one does not. Nothing outside `src/platform/steam_backend.gd` may call Steam. `tools/steam_check.gd` is the one tool that does, to check the adapter.

## The sim rule

Everything that decides the outcome of the game lives in `src/sim/` as `RefCounted` classes:

- no `Node`, no autoload access, no `Input`, no `Time`, no global `randi()`;
- randomness only through `SimRng` (seeded, state can be saved and restored);
- time only through `step()` calls. The view turns frame time into steps with `FixedTick`.

This makes a run reproducible from its seed (daily runs, replays, bug reports) and lets unit
tests run thousands of ticks in milliseconds. A whole 20 wave run takes about 1.5 seconds
headless, which is what makes the balance test possible.

## Autoloads

Order in `project.godot` matters (later ones use earlier ones).

| Name | File | Job |
| --- | --- | --- |
| `Events` | `src/autoload/events.gd` | Signal bus only. No state. |
| `Settings` | `src/autoload/settings.gd` | Loads `user://settings.cfg` into `SettingsData`, applies it at boot and on change. |
| `Platform` | `src/autoload/platform.gd` | Owns `backend`, `iap`, `entitlements`. Pumps SDK callbacks. |
| `Save` | `src/autoload/save.gd` | Holds the loaded save dictionary; files are handled by `SaveStore`. |
| `Audio` | `src/autoload/audio.gd` | Pooled SFX and UI players, the music (`MusicPlayer`, `docs/music.md`), automatic button sounds. |
| `InputHints` | `src/autoload/input_hints.gd` | Tracks the last used device for glyph hints. |
| `Mobile` | `src/autoload/mobile.gd` | Android back button, safe area changes, phone UI switch. See `docs/mobile.md`. |
| `SceneRouter` | `src/autoload/scene_router.gd` | Scene changes with a fade, global toast, dev tools hook. |

None of them contain game rules. Each keeps its logic in a plain class that is unit tested
(`SettingsData`, `SaveStore`, `SaveMigrations`, `InputGlyphs`, `PlatformFactory`, ...).
`InputHints` was added to the list in the original brief because device tracking needs
`_input` and fits none of the others.

## Platform and store

```
game code
   |  Platform.entitlements.is_full_game() / owns_dlc(id) / owns(product)
   |  Platform.iap.purchase(product) / request_products()
   |  Platform.backend.unlock_achievement / set_stat_int / submit_score / fetch_top ...
   v
Entitlements ----> IapBackend ------------> NullIap                (editor, tests, no SDK)
     |                  \-----------------> PlatformInventoryIap   (Steam Inventory Service)
     v                                              |
PlatformBackend <-----------------------------------/
     |---- NullBackend    local JSON: achievements, stats, leaderboards, inventory
     \---- SteamBackend   GodotSteam through Object.call(), only if the extension is loaded
```

- `PlatformFactory.create()` uses `SteamBackend` only when `ClassDB.class_exists("Steam")`,
  the singleton exists, Steam was not switched off (`--no-steam` or `NO_STEAM=1`) and
  `steamInitEx` reports success. Otherwise `NullBackend`.
- The GodotSteam 4.24 GDExtension is in `addons/godotsteam/`; its binaries are fetched by
  `tools\fetch_godotsteam.cmd`, not committed. The adapter is checked against the real
  Steam client with `tools\steam_check.cmd`. Details: `docs/steam-integration.md`.
- Every tool script runs with `NO_STEAM=1`, so tests never touch a real Steam account.
- `PlatformBackend` covers: achievements, stats (int and float), DLC ownership,
  leaderboards (`submit_score`, `fetch_top`, `fetch_around_player`) and the hosted item store
  (`list_store_items`, `start_purchase`, `owned_items`), the store page
  (`open_store_page`) and rich presence. Answers that need the
  network arrive as signals. Connect before calling: `NullBackend` emits before the call
  returns, `SteamBackend` on a later `tick()`.
- Cloud saves are Steam Auto-Cloud: configured in Steamworks, no code.
- `ISteamMicroTxn` is deliberately not used. It needs an own web server.
- No paid random rewards. Every `StoreItem` / `StoreProduct` has fixed, listed content.
- Business models (`Entitlements.Model`):
  - `PREMIUM` (desktop): the purchase is the unlock. The demo is a separate export with the
    feature tag `demo` (`OS.has_feature("demo")`). DLC is asked from the platform.
  - `FREE_WITH_UNLOCK` (mobile): free download, one non-consumable product
    (`GameConfig.FULL_UNLOCK_PRODUCT`) unlocks the full game through the `IapBackend`.
- In `NullBackend` and `NullIap` purchases succeed only in debug builds
  (`simulate_purchases`), so a release build without a real store never hands out paid items.

Game code asks `owns(...)` and never calls a store SDK.

## Save

`SaveStore` (JSON):

- every file has an integer `version`; `SaveMigrations.migrate()` upgrades step by step
  (`_v1_to_v2`, `_v2_to_v3`, ...) and fills keys that are missing;
- atomic write: write `save.json.tmp`, parse it back, move the old file to `save.json.bak`,
  rename the temp file over `save.json`;
- recovery: broken main file is moved to `save.json.corrupt` and the backup is used; with
  no usable backup the game starts with defaults; a file from a newer build is kept as
  `save.json.newer` and never overwritten in place;
- `SaveStore.last_status` tells what happened, `Save` turns it into a toast.

To change the format: bump `CURRENT_VERSION`, add one migration step, add
`test/fixtures/saves/vN.json` and a test. Old steps are never edited.

## Settings

`SettingsData` holds the values; `Settings` applies them: master / music / SFX volume (the
UI bus follows SFX), window mode, vsync, text and interface size (`content_scale_factor`),
language, reduced motion, color-safe palette flag, flashing effects,
battery saver (phones), glow and soft focus (`high_quality`, off on phones at first) and input bindings. The color-safe flag also reaches the shaders as the
global value `color_safe` (health bars go from orange to blue instead of red to green), the
flash setting scales the white hit flash of the bugs (`FramePacing.flash`). `FramePacing`
decides the frame cap: none on desktops (vsync), 60 on phones, 30 with the battery saver and on
every device while the pause menu is open. Bindings
are stored as `InputEvent` objects in the config file, only for actions the player changed.
`ui_*` actions are not rebindable so menus always work.

## UI

- Base size 1920x1080, stretch mode `canvas_items`, aspect `expand`. 1280x800 (Steam Deck),
  16:10 and ultrawide get more space instead of bars. Layout uses containers and margins,
  never fixed screen positions.
- The smallest font in the theme is 24 px, which is 16 px on a 1280x800 screen. A test
  enforces it.
- `ThemeBuilder` builds the theme in code from `Palette`; `tools/build_theme.cmd` saves it
  to `src/ui/theme/main_theme.tres`, the project default theme. Font: Overpass
  (OFL), one variable file for every weight; `ThemeBuilder.slim()` is the narrow cut for tight places.
- Every screen works with keyboard, gamepad, mouse and touch: a first focus is set on
  open, focus states are visible, `UiOverlay` locks the screen below a modal and gives the
  focus back on close. In a run `Game.keep_focus()` hands the focus to the first control on
  show when it is nowhere or on a hidden one (the start row as a wave begins, after the pause).
- `ui_accept` and `ui_cancel` are overridden in `project.godot` to add gamepad A and B.
  Godot's defaults have no gamepad button for them.
- `InputGlyphs.MOVE` is one hint for the four directions ("D-Pad", "WASD").
- Gamepad prompts follow the pad that was used last (`InputGlyphs.pad_for`): Xbox labels,
  PlayStation (Cross, Circle, L1), Nintendo (the bottom button is B) and Steam Deck (View,
  Menu, L1). Steam sets `SteamDeck=1` on the Deck, which wins over the name of the pad.
- Credits (`CreditsScreen`) open from the settings and at the end of the story, over the house at night, and roll
  by themselves until the player scrolls (not with reduced motion). They show the
  licenses the engine, the font and GodotSteam ask for, with `Engine.get_license_text()`.
- Texts are translation keys from `locale/strings.csv` (en, sk). No literal UI text in code.
- Motion goes through `Juice` presets and respects the reduced motion setting.

## Dev tools

`DevTools` reads arguments after `--` and attaches a tool node from `tools/`:
`--autoplay=smoke|play|demo|looks|moments|gallery|padwin|endgame` (scripted playtest with screenshots; `endgame` walks the pages of a long-played save, the garden boss, a weekly run, endless wave 31 and the end of the demo; `moments` runs with
`--fixed-fps 60` and saves every second frame of the entry marker while building and as a wave
starts, an upgrade, a boss arriving and falling and the paper scraps, with a contact sheet per moment in `out/autoplay/moments`) , `--bench=N` (performance
bench with N bugs) and `--sfx-probe` (every sound by numbers and an offline mix of many pops,
`tools/sfx_probe.gd`). The `moments` run also records pops in a crowd.
The `tools/`, `test/`, `docs/`, `ci/` folders and gdUnit4 are excluded from exports.

## Brickfort

### Game speed

The speed button multiplies the frame time that `FixedTick` turns into sim ticks. It never
touches `Engine.time_scale`, which belongs to `HitStop` alone, so the two cannot overwrite
each other (`game_flow_test.gd` checks it).

### Sim (`src/sim/`)

| Class | Job |
| --- | --- |
| `TdSim` | One run: phases BUILD / WAVE / WON / LOST, coins, lives, brick offers, sticker offers, buying toys, undo of the last brick, `step()` at 30 ticks per second, `to_dict` / `from_dict` |
| `TdGrid` | 11 x 15 floor of one room (holes, toy box, conveyor belts, the pipe and the stops of the wagon from `RoomCatalog`), bricks and studs, breadth-first distance field to the toy box, placement check (`OK`, `OCCUPIED`, `RESERVED`, `BELT`, `PIPE`, `BLOCKS_PATH`), path of every entry |
| `TdEnemies` | All bugs as packed arrays (struct of arrays): movement along the distance field, slows, stuns and pushes, shells, roach sprints, champions, guards and tails of the bosses |
| `TdHabits`, `TdTricks` | What bugs do by themselves (broods, stomps, rolling up, healing, charges); toys that do not simply shoot (surprise box, clay, magnifying glass, train, paint, dolls, frog) |
| `TdPaint`, `TdHurt`, `TdAreas` | Wet paint on the bugs; what is left of a hit after armor, paint and stickers; slows, stuns, paint and gulps around a spot, and the damage of a beam or a bullet along a line |
| `TdPairs`, `TdPots`, `TdRolls` | The five pairs of toys (docs/together.md), owned by `TdCombat.pairs`: spark, painted track and catch, clay pots that shut a cell of the grid (`TdGrid.shut`), whipped marbles. They are asked by distance every time and remember no toy |
| `TdKit`, `TdBotKit` | The six toys of a run: owned, chosen, open or not. While `TdKit.is_open()` nothing can be bought and no wave starts. What the bots know of kits and pairs |
| `TdSpots` | What the place of a toy gives it: studs, brick color, neighbours, stickers. Asked by `TdCombat.refresh()` |
| `Evening`, `WaveCard` | The cards of a run (docs/cards.md): dealt from seed, room and step with a random stream of their own; `WavePlan.evening` is asked for the card of a wave. Without cards it is empty and the table is played as it stands |
| `TdCards`, `TdAct` (`src/sim/acts/`) | The table with two cards, the rule of the card that is played, its gift. One small class per special card and guest: `lay()` in the build phase, `start()`, `spawned()`, `step()`, `finish()` in the wave. `TdAct` itself does nothing |
| `NightRun`, `NightPlan`, `TdSuitcase` | The long night: `NightRun.next()` makes the sim of the next room and hands hearts, stickers and numbers on; `NightPlan` is a `WavePlan` whose waves come out of the normal run of the room; the suitcase gives its toys away for nothing (`TdSim.toys_left`, `toy_price`) |
| `TdDeed`, `TdBotDeed` | The promise of a run (`WavePlan.deed`): counted while building, judged when a wave starts, and how a bot keeps it |
| `WhimCatalog`, `TdWhims`, `TdBotWhims` | The whims of the house after the ending (docs/late-game.md): `WavePlan.whims`, the last one awake from the wave `wakes`; rules like any other, the biscuit is a cell of the grid (`TdGrid.plate`) that `ahead_flow` leads to first. `WhimBook` keeps what was met and won |
| `TdWalk` | The steps of a bug from cell to cell and the way of a flyer, called by `TdEnemies.step()` |
| `KeepsakeCatalog` | The one thing taken along into a run; its effects are a list of rules (`KeepsakeCatalog.rules`) |
| `TdLumps`, `TdTracks`, `TdFire`, `TdPush` | Lumps of clay on the way, trains under way, burning bugs, bugs that slide back |
| `RunSave` | `TdSim.to_dict` / `from_dict` in one place |
| `TdPopRules`, `TdPuddles` | What happens around a popped bug (explosions, jam, extra coins); jam puddles |
| `TdCombat`, `TdTower` | Toys: targeting, cooldowns, what each variant (bought, A1, A2, B1, B2) does, marbles and planes in one flat buffer. `refresh()` works out studs, stickers, drums and neighbours once, not per shot |
| `RunStats` | Damage, pops and help per bought toy, for the statistics screen |
| `TdEvents` | Flat list of what happened in a tick (fire, impact, died, leaked, wave cleared, a boss stepping in ...). The view reads it for effects and sound and clears it |
| `TdLift`, `LyingBrick`, `TdUndo` | A brick that lies is picked up and laid somewhere else with its toys, the first one in a build phase for nothing, the first three when the room moved. Until it lies nothing in the sim has changed. `TdGrid.piece` says which cells are one brick, `LyingBrick` reads shape, turn and stud back from them; undo takes back the last act, new or lifted |
| `LooseBrick`, `TdSim.loose` | A brick that a worm or the room took off the rug, with its toys and their seats. It is the first offer of the next build phase |
| `TdWorm` | The woodworms: which brick costs each of them the most steps (`look`), the marks for the build phase, the gnawing |
| `TdMoves`, `MoveCatalog` | When bricks can be lifted, when worms come, when ball, plug and trapdoor move and what falls out then. `ahead()` is the rug after the next move, for the view, the tips and the bot |
| `TdCounsel` | Which toy the floor lacks for the next wave, for the pennant in the shop and the novice bot |
| `TdMoments` | The moment of a boss: who gathers itself, who lies on its back, what was missed ([bosses.md](bosses.md)). `BossTilt` and `FlickHand` show it |
| `TideCatalog` | Where the water of the cellar stands after which wave, from the seed alone. `TdMoves` floods the rug, `TdBotTide` is what the bots think of it `TdMoves.next_tide()` is where it stands next, for the marks on the floor. `WaterLayer` draws sheet, wet floor and marks, `WaterMarks` the rings around bugs and the signs over toys |
| `LateCatalog`, `TdLate`, `SextonAct` | The four bugs and two guests after the ending: which run brings which, and what they do ([second-half.md](second-half.md)) |
| `TdRug` | A `TdGrid` as a whole: a copy to try something on, the save format, the cells of one brick |
| `BrickPiece`, `RunSetup`, `RunRules` | An offered piece; what a profile may use in a run; `RunRules` holds every rule in force and is the one place where they are joined (see Rules below) |
| `SpawnQueue` | The bugs of the wave under way that are still behind the doors: when and where each one comes, and how many are left per door |
| `WavePlan` | Who comes in which wave and what it pays: normal, with ladder rules, endless, with weekly twists or one puzzle wave. `TdSim.plan` is the only place that knows the mode |
| `TdQueue` | Keeps wide bugs of one lane apart. Asks only the bugs of the same cell and lane, and nobody at all behind one that stands: a jam of 300 was the slowest thing in the sim |
| `TdFlick` | The three flicks of the player in a wave: how many are left, when the next one comes back, what one does |
| `TdLuggage` | Who carries what in this wave, and what the thing does when its bug pops |
| `TdPuzzleSim` | A puzzle box: glued bricks, a fixed stock of pieces and toys, `retry()` and `clear_all()`, `apply_layout()` for solutions |
| `TdBot` | Plays a run by itself in four styles: MAZER (longest way first), FOCUS (builds around its toys), NOVICE (short sighted, spends late), CARELESS (random bricks, soldiers only). Used by the balance test, the menu backdrop, the bench and the scripted playtest. `TdBotLate` holds what it knows about a full rug of an endless run, `TdBotMaze` what it does with bricks that lie (nothing, well, at random) and with the marks of the worm |
| `TdJoin` | Endless run: which finished toys can be joined into one, and the limit of the rug |

In the garden the grid has `stops`: the toy box stands on one of them, `TdGrid.ahead_dist` and
`ahead_flow` are a second field to the next one, and bugs with `TdEnemies.ahead` follow it. The
stop follows from the wave number (`WavePlan.box_moves`), so a saved run needs no extra field; a
kick of the dung beetle moves it only until the end of the wave.

Bricks can only be placed between waves, so only a kicked wagon and a woodworm change the way while bugs walk;
both call `TdSim.floor_changed()`. A piece
that would cut any active entry off from the toy box is refused by `TdGrid.check` and the
view shows why.

### Data (`src/data/`)

`ToyCatalog`, `EnemyCatalog`, `WaveTable` (20 waves per room, sticker waves, hp scaling,
the ladder rules that change who comes, the full first waves of the steps 0 to 2; the endless run and
the steps above ask `WaveTable.plain`), `CardCatalog` (the cards of an evening), `LuggageCatalog` (who carries what, by room and wave),
`KitCatalog` (the four suggested kits, what a kit must have), `PairCatalog` (the pairs, their toys and numbers), `PairBook` (found pairs and the last kit in the save),
`StickerCatalog` (30, each a list of rules; 15 numbers of older ones stay reserved), `ToyFacts` (everything else a toy is asked about: when it opens, how the bots and the hints judge it), `Rule`, `RoomCatalog` (holes, toy box,
belts, pipes, stops of the wagon), `MoveCatalog` (what moves in the quiet rooms, and when), `LadderCatalog` (the ten difficulty steps), `BrickCatalog` (11 shapes, 3 special studs), `MetaCatalog` (what stands on the shelf, what stars
buy and which items belong to the full game), `MetaProgress` (stars, unlocks, progress
per room, records, the endless lists, weekly bests, puzzle marks, the saved run, daily bests,
seen hints inside the save dictionary), `EndlessTable`, `TwistCatalog` (weekly rules),
`DeedCatalog` (the promises about the maze), `PuzzleCatalog` / `LatePuzzles` / `GardenPuzzles` / `PuzzleDef`, `AchievementCatalog` / `AchievementBook`.

How a run starts and ends is plain data too: `RunRequest` says what the next game scene
plays, `RunStart` turns it and the profile into a sim (and refuses what is not open),
`DailyRules` the twist and the toy box of a date,
`RunBook` books a finished run into the save (stars, lists, boards, news, achievements),
`RunReview` says why a run was lost, `HelpParcel` what the next try gets for it,
`EndlessGoal` what an endless run leaves to aim for, `StairsCatalog` what lies on its stairs, `NightCatalog` the route, the rules and the numbers of
the long night, and
`NextStep` works out the one goal the menu and the results offer next. `Road` knows the keys and the doors, `ToyGifts`
the toy after a run, `RoadGoals` the goals of the evening and the month ([road.md](road.md)). `LateBook` knows who has crept
in after the ending and lets them into a run; the sim is told in the plan and never asks the profile.

### Rules (`Rule`, `RunRules`)

A step of the ladder, a twist, a card, a keepsake, a sticker and a help parcel all say what they do in
the same words: a list of `[Rule.Kind, value]`, for toys and hits also a `Rule.When` (stands on red, has
no neighbour, hits a slowed bug). Each kind has one way to join (times, plus, least, on), and
`RunRules` joins them, so two sources that change the same thing never need to know of each other.
`WavePlan.rule_lists()` gives the lists of the evening, `RunRules.add_sticker()` adds the taken ones.
The code that acts asks `rules.of(kind)`, `number(kind)` or `on(kind)`, never who the rule came from. A new
sticker of known kinds is one row, its glyph and its two texts.

A new toy is a row in `ToyCatalog` and in the tables of `ToyFacts`, what it does in `TdTricks`, its shot
in `ToyShots`, its model and its texts. `test/unit/layer_test.gd` holds that at four files.
A new bug is a row in `EnemyCatalog`, its answers in `ToyFacts`, its waves in `WaveTable`, its row in `BugLooks` (bits,
sound, crowd), its habit in `TdHabits` and its model and texts: at most six files, held by the same test.

### View (`src/game/`)

```
Game (Control, game.tscn)      steps the sim, plays events, saves, opens overlays
  RoomView (Node3D)            camera fit for portrait / landscape, light, picking; `stage()` is the low
                               view of the menu, `set_quality()` the glow and the ambient occlusion.
                               Both have a wide lens and stand low enough to see the wall:
                               `HEADROOM` (landscape) and `HEADROOM_TALL` (portrait) are the least
                               share of the free screen above the rug, and all that is left over
                               goes there too
    RoomMoments                the big moments: dims or lifts the light, comes closer once the run is over, rings and
                               paper scraps; with reduced motion only light, rings and scraps;
                               `night_share()` is the dark after a loss, drawn by `RoomLens`
    FirstDraw                  draws every hidden material and the digits once as specks while the room
                               opens, then frees itself: a shader compiled in the middle of a wave
                               held the picture for up to 28 ms
    RoomLight, RoomAir         the one lamp of each room and the moonlight, dust in the light, shafts
                               of moonlight (high quality only)
    WallKit                    the walls as big as a house and what hangs on them: windows with the
                               night outside, curtains, shelves; in the garden the hedge and the house.
                               `sink()` lowers the walls behind the rug in a landscape run, so that
                               the window is on the screen; the menu puts them back
    RoomDecor, BedroomDecor, KitchenDecor, BathroomDecor, AtticDecor, GardenDecor   what stands around it
                               (the bedroom door stays shut until bugs come through it)
    FloorFinds, RoomProps      what lies on the floor off the rug and gives each room its story; a
                               smaller set for portrait in the two strips beside the rug
    WagonLayer                 the wagon of the garden, the ghost of its next stop, the trophy
    BeltLayer, PipeLayer       the conveyor belts, the pipe
    MoveLayer                  the moving maze: `LiftView` (the brick in the hand with its toys, chalk where it
                               came from), `WormMarks` (tooth marks, holes, sawdust, the knock), `RoomMover`
                               (beach ball, plugs, trapdoors, chalk at the next place), bricks that rattle
                               and bricks that break out. It also fills the `later` path. `Chalk` draws the dashes
    GroundLayer                lumps of clay, trains under way, rays and fire
    BrickLayer                 one MultiMesh of bricks and one per kind of stud, ghost piece, drop and
                               squash
    ToyBatches                 also draws the dark tile under every toy, one MultiMesh for all
    ToyLayer                   how every toy stands (`ToyPose`): turning heads, recoil, breathing and looking around while no bug
                               is up, range ring, cursor. The foot of a toy stands still in a wave. No node
                               per toy: `ToyBatches` draws all feet and heads of a model at once
    ToyShots                   the shape and color of the shot of every toy
    EnemyLayer                 one MultiMesh per bug model with an ink pass and one more that draws a
                               bug through what hides it (`xray.gdshader`: bugs write 1 into the
                               stencil, toys and bricks 0, the pass draws where something nearer
                               lies). Health bars per bug, none in a crowd. In a crowd bugs are drawn smaller, in two files, light and dark in
                               turns like a chess board; bugs that come in rows (`SWARM`) are one
                               solid shape and keep their files always; the first bug keeps its size and is drawn in front.
                               Bugs that would stand in each other are pushed apart (`BugCrowd`), and
                               every bug is posed anew about 30 times a second, a part of them in each
                               frame; between two poses it only walks on. Only the picture: the places
                               in the sim are the same
    BugMeshes, BugBars         the model of every kind, and the health bars
    BugGangs, GangBadges       a heap of one kind as one bigger bug with a number
    HeapLight                  one soft light on the floor per crowded cell; it swells and fades slowly
    LuggageLayer, LoadShots    what bugs carry, and what happens when they lose it
    FlickHand, FlickAim        the jointed wooden hand that points at the bug a flick would hit, and which one that is
    ToyTags                    how many bugs every toy popped, for a few seconds after a wave
    GoneBugs                   the last moment of a bug that popped
    FxLayer                    pooled tracers, beams, rings, bursts, paper scraps, projectiles,
                               effects on a beat (`later`); shots, hits and rings are three pools of
                               `FxCards`, one draw call each; small hits come at most every `HIT_REST` in one cell;
                               pops have pools of their own and a floor
                               on their size, so a crowd and its hits do not swallow them
    PathLayer x2               chevrons: current path and the preview. They drift while building and
                               stand still in a wave (`drift`), as the belts run only in a wave (`run`)
    EntryLayer                 a red ring, an arrow and the number of bugs still to come at every door
                               (`SpawnQueue.by_entry`), off in the menu (`numbered`)
    BoxAlarm                   the red ring at the toy box while bugs are close: it glows, it never beats
  RoomLens (ColorRect)         darker corners, and with high quality a blur at the near and far edge; `dim()` lets
                               the moonlight fall but for a pool of light around the toy box
  MomentCard                   the ribbon with the name of a boss, a boss that fell, the end of a run
  GameHud (Control)            the tray (numbers of the run, offers, toys, undo, start or speed),
                               pause (`HudTop`), hints; the tray fades
                               away when the run is over, so it never shows through the results
    TrayBody, TrayLook         the tray as a piece of furniture of the room (`tray.gdshader`: frame,
                               boards, screws) and its colors by room. It stands at the edge of the
                               screen. In portrait it is as high as the run needs (`_size_tray`), and
                               `tray_changed` frames the room again
    HudTop                     lives, coins, wave and way on the upper board of the tray, the
                               flicks (`FlickBadge`) and pause over the room
    HudBand                    numbers and lane along the upper edge, only on a phone on its side
    WaveCalls                  the button of `TdCall`, and waves that start by themselves
    TrayBoard                  the lane for news, tips, status, the health of a boss and the bugs
                               left in the wave under way
    ToyShop, ToyButton         the niches: columns and height by the number of toys, what they give up
                               when room is short. Up to six toys beside the rug and up to eight in portrait
                               have wide niches; more toys stand in glass cases (`plain`) that they fill,
                               with a short name under each until it was built once in this save, later
                               only for the one that is pointed at, in focus or in the hand. In portrait
                               they are two rows of seven. The toys of a puzzle
                               box stand in one row there (`boxed`). `peeked` says which
                               toy is under the pointer, the finger or the focus
    ToyCard                    name, price, effect, numbers and the next step of that toy, before a
                               coin is spent
    TowerPanel                 the toy the player tapped
    WaveStrip                  bugs of the next wave or big cards of those left in the wave under
                               way, stickers of the run, on a dark note; in portrait it is one slim
                               row while a wave runs, and in the build phase the note stands beside
                               the start button (`low`); the stickers wrap into rows,
                               so the tray never grows over the rug. `BugFacts` says for each bug its
                               trait and the toys of the player that help (`BugCounsel` in src/data,
                               read from the catalogs): as a card in portrait, as a line of a list
                               beside the rug (`_add_lines`). A lone bug gets a `BugPortrait` there
    OfferRow                   the bricks on offer and Skip
    CardsPage, EveningCard     the two cards before a wave, a modal page that can be pushed aside to
                               look at the room. `EveningPlay` opens it, tells of the guest and gives the
                               events of the cards their sounds and words
    KitPage, KitTile           six toys go along: four suggestions, the owned toys, what is missing.
                               `TogetherPlay` opens it, shows a pair the first time and tells the shelf
    PairPlate, PairsPage       the picture of a pair; the page of the five pairs behind the shelf
    HoleButton                 beside the start button when the wave comes through two doors: both holes
                               open, or one of them shut for half the gift
    PaceButton                 the speed, in the place of the start button while a wave runs
    PuzzleNote                 the picture, the lesson and the stars of the puzzle box
  TouchGuard                   drops the mouse motion that Windows sends for a resting pointer while a
                               finger is down (`InputHints.guard`); it used to cancel taps on buttons
  BuildInput (Node)            pointer, touch, keyboard and gamepad -> sim calls; a finger holds a
                               brick by its lowest row above the finger, Sell at a loss asks twice.
                               `BuildView` draws what it holds, `HeldPiece` says where a piece is held,
                               `LiftHand` tells a tap from a drag on a brick that lies
  MoveNews, MazeSounds         words and sounds of the moving maze
  WaveStrip taps               a tapped bug or sticker says what it does in the lane (GameHud.tell),
                               until the player does the next thing. A pad or the keys walk onto it
                               and read the same
  BuildTips                    onboarding tips, the status line and the button hints; tips that say
                               "tap" name the pad buttons when a pad is in the hand (`worded`)
  NightPlay                    from one room of a long night to the next: NightStairsScreen (two doors,
                               two things of StairsCatalog), NightPackScreen with its
                               NightCards, and the saved run
  PuzzlePlay (Node)            hints, retry and clear of a puzzle box
  ResultsHero                  two pictures on the results: the boss or the bug that got in, and the
                               toy that did the most
  StickerPicker / ResultsScreen / PuzzleDoneScreen / StatsScreen / PauseMenu   overlays
                               (the pause names room, kind of run and wave, Game.where_line(), and restarts
                               a run after asking)

MainMenu                       NextCard (the next goal), four MenuTile, three icon buttons
  RoomSelectScreen / ShelfScreen / UpsellScreen
  ToyGiftPage                  the toy after a run: one of two
  KitPage, KitTile, KitBoard   six toys for a run: suggestions, tiles, and which toy answers which bug
  DeedRow, DeedBadge           the three promises of a room, and the one of the run beside the pause button;
                               DeedPlay draws its places in chalk and warns once, DeedGlyph the drawings.
                               The whims stand in the same row and badge (WhimGlyph); WhimLayer puts them on the
                               rug, WhimPlay tells when the house stirs and when one wakes
  GoalLines                    the goal of the evening and of the month under the big card
  WindowWatch                  tells when the window is left or made small: the run pauses
  RoomCard, KeepsakeRow        one room (every card keeps room for the longest rule, so the
                               pictures and names line up), what is taken along
  ShelfView, ShelfPlace        the toy shelf as a real one in 3D with the models of the game, and the
                               place of one unlock on it: frame of the focus, its price in stars
  PuzzleCard, PuzzleTile       the box the player looks at, big, and one box on the shelf
  MenuPage                     base of PuzzleScreen, ChallengesScreen and AchievementsScreen
  PageHead                     the head of every panel: the title over a thin line in the color of the page (`dress`)
                               and the headings inside a page (`section`)
```

All meshes are generated by `MeshKit` (vertex colors); shaders are in
`src/game/shaders/`. `surface.gdshader` is the one opaque material of bricks, toys and furniture:
`MeshKit.finish()` says what a part is made of (old plastic, brass, tin, steel, wood, cloth, stone, wax, lamp), it is
stored in the alpha of the vertex color. Wear, scratches, dust and rust come from one small texture with four kinds of noise,
`assets/textures/grain.png`, made by `tools\build_grain.cmd`. `bug.gdshader` moves legs and wings by per instance
data, `ink.gdshader` is the dark edge of bugs and toys, `rug.gdshader`, `ground.gdshader` and `wall.gdshader` draw
the rugs, floors and walls with a style per room.
`night.gdshaderinc` holds the light all surfaces share: how the lamp falls off, the moon and its patch from the window,
two small lights per room and a map of the bricks and toys for contact shadows (`GameMaterials.show_map`).
The global value `lit` turns lamp and moon down after a loss. Nothing in the light flickers.
Room materials are made per room: call `GameMaterials.use(room)` first. Shots are ribbons
(`streak.gdshader`) and hits are flat pictures (`flash.gdshader`), each with a style per toy. `calm.gdshaderinc` holds the global value
`calm`: `RoomView.hush()` raises it while a wave runs, bricks, toys and floors step back by it. Sounds are
synthesized: `SfxVoice` builds one sound from layers with a fixed peak, `ToyRoomSounds` holds the
voices of toys, bugs and bosses and the big moments (an upgrade, a boss at the door, a
cleared wave, the windows of the house), `GameSfx` registers and plays them. `SfxGate` keeps
the gap of each sound, gives the fight five starts per 100 ms (three of them at most for shots
and hits, so pops find room) and turns the crowd down; `Audio` gives a new sound a free player.
When all 14 are busy a sound of the fight is left out: one cut off in its middle clicks, and many of
them crackled in late waves. A moment (a sound without a gap) always finds a player. The master bus has a limiter.

### Orientation

One build serves phones in portrait and desktops in landscape. `ScreenFit` (hooked in
`SceneRouter`) switches the content scale base between 1080x1920 and 1920x1080 when the
window changes shape. It also knows a phone by its points (`is_small`) and tells `Letters`: there nothing is
written smaller than 31 units, which is 11 points on a screen 390 wide or high. A size of its own is set with
`Letters.put()`, never with `add_theme_font_size_override`; hand-drawn words ask `Letters.of()`. On a phone on
its side `HudBand` takes the numbers and the message lane out of the tray and puts them on a board along the
upper edge, so the tray has room for larger bugs and toys. `GameHud.layout()` moves the tray to the bottom (portrait) or to the
right (landscape) and `RoomView.fit()` frames the rug inside the free rectangle; in
landscape the camera looks from the side so the long axis of the rug runs across the
screen. `BuildInput` turns direction keys accordingly.

### Renderer

The project uses the Compatibility renderer (OpenGL ES 3) on every platform. Reasons:
it runs on the widest range of phones (including ones without Vulkan), it is what CI can
run under a virtual display, and the look needs nothing Compatibility lacks: one
directional light with a shadow, unshaded and simple lit shaders. Glow, ambient occlusion and the
lens blur are extras of the quality setting; nothing depends on them. MSAA is
4x on desktop and 2x on mobile. Cost is kept flat by drawing bricks and bugs as MultiMeshes
(about 310 draw calls with 300 bugs and 21 toys of all kinds, shadows included).
A material or a mesh of its own per copy is a draw call of its own, and hiding a layer saves
little: most of a frame is script, so count what runs per bug first. Measured numbers are in `docs/testing.md`.

### Save

Without a new version 0.31.0 added `whims_met` and `whims_won` (sets of whims as numbers), `whims` and `wakes` to the plan of a run, `plate` and `scent` to
its rug, and `whims` to a saved long night. Without a new version 0.29.0 added the stranger (who comes) to a saved long night. Without a new version 0.27.0 added `late` and `second` to the plan of a run and `late_runs` and `late_<room>` to
`records` (runs after the ending, in all and per room). Without a new version 0.26.0 added `falls` (goals lost by kind) and `fall_row` (the last ones in a row), see `Falls`, and
`rooms.<id>.waves`; a save without it counts its wins. Save version 8 added `opened` (what was open before the doors had keys: nobody loses anything), `halves` (half keys),
`trail` (the places of the last runs), `gifts` (toys that wait to be picked, and their order) and `rooms.<id>.deeds`.
Version 7 counts the lost runs per room (`rooms.<id>.losses`) and whether the player wants
the parcel (`help_off`). Version 6 added `records` (counters of the achievements), `endless` (eight best runs per
room), `weekly`, `puzzles` (1 solved, 2 solved without a hint) and `achievements`. Version 5 added `rooms` (best wave, wins and highest won step per room) and `last` (the
room and step chosen last). Version 4 added `profile.stars`, `profile.wins`, `profile.best_wave`, `unlocked`,
`daily`, `run` (the sim of a run in progress) and `hints`. The run is written after every
build action, so killing the app loses at most the wave in progress.
