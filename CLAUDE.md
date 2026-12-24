# Conventions for agents working in this repository

Brickfort: a maze-building tower defense roguelite in a toy room. Design in `docs/gdd.md`,
open work in `docs/plan.md`.

Godot 4.7.2 standard build (not .NET). GDScript only. Read `docs/architecture.md` first.

## Hard rules

- Static typing everywhere. `untyped_declaration`, `unsafe_property_access`,
  `unsafe_method_access`, `unsafe_cast` and `unsafe_call_argument` are errors in
  `project.godot`. Do not lower them; fix the code (typed locals, `is` checks before use).
- Game rules live only in `src/sim/` as `RefCounted` classes: no `Node`, no autoloads, no
  `Input`, no `Time`, no global `randi()` / `randf()`. Randomness through `SimRng`, time
  through `step()`.
- Autoloads never contain game rules. Put logic in a plain class and test it.
- No store or platform SDK calls outside `src/platform/` and `src/store/`. Game code asks
  `Platform.entitlements` / `Platform.iap` / `Platform.backend`.
- No paid random rewards. No `ISteamMicroTxn` (needs an own server).
- UI text is a translation key from `locale/strings.csv` with both `en` and `sk` filled.
- Every screen must work with keyboard, gamepad, mouse and touch: set a first focus, keep
  focus states visible, open modals with `UiOverlay.open` and close with `UiOverlay.close`.
- Never use the em dash or en dash characters anywhere. Plain hyphen only.
- Commits: short imperative subject, no AI attribution, no Co-Authored-By lines.
- Never chain tests and `git push` in one command. Run, read the result, then push.
- Documents go in `docs/`. Update them in the same change as the code.
- No secrets, keys, personal e-mail addresses or local user paths in the repository.
  Only assets whose license allows redistribution, with the license file next to them.

## Commands (Windows, from the repository root)

```
tools\lint.cmd                       gdformat --check, gdlint, compile all scripts
tools\lint.cmd --fix                 reformat first
tools\run_tests.cmd --headless       all tests, exit 0 = green (this is what CI runs)
tools\run_tests.cmd --headless res://test/unit/save_store_test.gd
tools\coverage_report.cmd            every non-view class must be named in a test
tools\autoplay.cmd [WxH] [smoke|play|demo|looks|moments|gallery|film|filmlong|story|touch|pad|padwin]  scripted playtest, out\autoplay
                                     add -sk for Slovak, -still for reduced motion
tools\screenshots.cmd                the whole playtest at 1920x1080, 1280x800 and 540x960
tools\bench.cmd [bugs]               performance bench, 300 bugs by default
tools\balance.cmd 48 [rooms] [ladder|step-N|endless|twists] [free] [novice]  bot runs, see the file
tools\career.cmd 64 [room] [free]     careers of new players until the first win
tools\build_theme.cmd                regenerate src\ui\theme\main_theme.tres
tools\export.cmd [demo]              release builds in build\
tools\android.cmd debug|run|log       Android debug APK, install and start, see docs\mobile.md
tools\build_icon.cmd                 redraw assets\icon from tools\icon_art.gd
tools\fetch_godotsteam.cmd           download the GodotSteam binaries (once per clone)
tools\steam_check.cmd                check the Steam adapter against the running Steam client
```

`GODOT_BIN` overrides the Godot executable. Lint needs `pip install "gdtoolkit==4.5.0"`.

## Workflow

1. Make the change with tests. New class outside the view folders: add a unit test that
   names it, or `tools\coverage_report.cmd` fails.
2. `tools\lint.cmd`, then `tools\run_tests.cmd --headless`.
3. Anything visible changed: run `tools\autoplay.cmd` and look at the PNG files yourself.
   The UI must look deliberate at 1920x1080, at 1280x800 and in portrait (540x960).
4. After adding a script with `class_name`, the class cache must be refreshed
   (`godot --headless --path . --import`); the tool scripts do it for you.

## Brickfort rules

- The run is `TdSim` (`src/sim/td_sim.gd`). The view never changes sim state except through
  its methods; `BuildInput` is the only place that turns input into those calls.
- Bricks are placed only in the build phase. The sim is saved only in the build phase
  (`TdSim.to_dict`); a wave in progress resumes from the build phase before it.
- Numbers live in the catalogs in `src/data/` (`ToyCatalog`, `EnemyCatalog`, `WaveTable`,
  `CardCatalog`, `LuggageCatalog`, `StickerCatalog`, `BrickCatalog`, `MetaCatalog`, `RoomCatalog`, `LadderCatalog`,
  `EndlessTable`, `TwistCatalog`, `PuzzleCatalog`, `AchievementCatalog`). After
  changing one, run
  `tools\balance.cmd 48` (two bots) and keep `test/unit/balance_test.gd` green. A change of
  toys or bugs can break a puzzle box: `test/unit/puzzle_test.gd` says which, and
  `tools/puzzle_lab.gd -- 400 find <id>` finds a new solution and the right health.
- Which mode a run has is known only to `WavePlan`; how a run starts and what it pays is in
  `RunStart` and `RunBook`, the next goal in `NextStep`. Screens do not decide it.
- Toy tables have five columns: bought, A1, A2, B1, B2 (`ToyCatalog.variant`). Enums of bugs
  and stickers are part of the save format: append, never reorder.
- The game speed multiplies the sim ticks. Only `HitStop` may write `Engine.time_scale`.
- Art is code: meshes from `MeshKit`, shaders in `src/game/shaders/`, sounds from `GameSfx`.
  No imported textures or audio files.
- Both orientations always: `GameHud.layout(portrait)` and `RoomView.fit()`. Check a change
  in `540x960` and in `1920x1080`.
- Materials of a room: `GameMaterials.use(room)` before creating them. What a part is made of:
  `kit.finish(MeshKit.Finish.TIN)`. New panel: `BrickHeader.dress(panel, title, color)`.
- `plastic.gdshader` stays opaque. Writing `ALPHA` there puts bricks and toys in the
  transparent pass and toys vanish behind the bricks; see-through things use `ghost.gdshader`.
- `SteamBackend` writes nothing while the app id is 480 (`can_write()`). Keep that guard.
- Bugs are drawn by `EnemyLayer` with one MultiMesh per model, toys by `ToyBatches`, shots by
  `FxCards`. Never a node per bug, toy or shot.
- Luggage and the full first waves count only on the steps 0 to 2: the upper ladder and the
  endless run must give the bots the same results after a change of either.
- Packed arrays are passed by reference. A flat buffer (`TdCombat.shot_data`) is fine;
  packed arrays stored inside an `Array` are not relied on.
- A `-s` tool script with a compile error hangs. Run `tools\lint.cmd` first and wrap long
  runs in a timeout.

## Gotchas found while building the template

- Godot's default `ui_accept` / `ui_cancel` have no gamepad button. They are overridden in
  `project.godot`; keep the override.
- `Control.set_anchors_preset` on a node that is not laid out yet gives a zero sized
  control. Use `set_anchors_and_offsets_preset`.
- Do not tween the position of a container child: the container sets it. Slide a node
  that is placed by anchors (see `Juice.slide_in`).
- A `SceneTree` script run with `-s` cannot use autoload names in `_init`. Tools that need
  autoloads work in `_process`.
- Folders `out/`, `build/` and `reports/` hold a `.gdignore` so Godot does not import
  screenshots and builds. Keep those files.
- gdUnit4 `scene_runner` scenes must not call `SceneRouter.go_to`: it would replace the
  test runner's scene. Scene changes are covered by the autoplay smoke run.
- Typed parameters reject freed objects at the call site. Hold possibly freed nodes in a
  `Variant` and check `is_instance_valid` first (see `ObjectPool.acquire`).
- gdtoolkit 4.5.0 parses everything used here, including typed dictionaries. If a newer
  syntax breaks `gdformat`, avoid the syntax.

## Mobile

- Read `docs/mobile.md` first. Never make or commit a release key.
- New full screen UI: `SafeArea.keep(content)`, not the background. Phone-only choices ask
  `Mobile.is_phone()`. Nothing is opened directly inside an application notification.
- `AudioStreamWAV.loop_end` is the last frame, not the length: `total` crashes on Android.
- After a change to `src/store/play_billing_iap.gd` keep `FakePlayBilling` equal to the plugin.

## Steam

- Read `docs/steam-integration.md` before touching `src/platform/steam_*.gd`.
- The binaries in `addons/godotsteam/win64` and `linux64` are fetched, never committed.
- Tools run with `NO_STEAM=1`. Only `tools\steam_check.cmd` uses the real Steam client; run
  it after every change to `SteamBackend` or `SteamLobby` and keep `FakeSteam` equal to the
  real signatures. It must not print or store the Steam id or the player's name.
- Steam answers arrive in `tick()`. `FakeSteam` does the same; tests pump with `tick()`.

## Changing shared pieces

- Save format: bump `SaveMigrations.CURRENT_VERSION`, add one step, one fixture, one test.
  Never edit an old step.
- Theme: edit `Palette` / `ThemeBuilder`, run `tools\build_theme.cmd`, commit the `.tres`.
- New setting: field in `SettingsData` (default, read, write, reset), setter and apply in
  `Settings`, a row in `settings_screen.gd`, keys in the CSV, tests for all three.
- New platform feature: add it to `PlatformBackend` with a local `NullBackend` version and
  tests first, then to `SteamBackend` and `FakeSteam`, then document it in `docs/release.md`.
