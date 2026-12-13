# Plan

## Done in the first playable (2026-12-13)

- The bedroom run: 20 waves, 5 toys with 2 upgrades, ants, spiders, dust bunnies (split),
  beetles (armor), wasps (fly), the ant queen, 12 stickers, 11 brick shapes, 3 special studs.
- Deterministic sim in `src/sim` with a bot; a headless balance test.
- Maze building with ghost, path length preview, refusal with a reason, turn, cancel.
- Portrait and landscape from one layout; mouse, touch, keyboard and gamepad.
- Toy shelf (stars unlock toys, studs, stickers), daily run with a leaderboard through
  `Platform.backend`, save and continue in the middle of a run.
- Free / demo gating through `Entitlements`, the full game screen after a win.
- Procedural meshes, shaders, sounds and music. English and Slovak.
- Undo of the last brick, preview of the next wave, stickers of the run in the tray, a one
  sentence introduction of every new bug, coin numbers.
- Lint, 289 tests, 100% class coverage, scripted playtest with a win and a loss, bench.

## Known weak points (most important first)

1. **Nobody has played a whole run by hand.** The scripted playtest drives the first
   bricks and toys with real input events and then lets the bot build. The feel of
   dragging on a real touch screen, the difficulty for a person and the length of a run
   are unproven. With everything unlocked the bot wins every seeded run, so the full set is
   probably too easy; with the free set it wins 2 of 10.
2. **Crowds are hard to read in portrait.** Late waves are a pile of bugs, beams and paper
   planes at thumb size. Dust bunnies merge into one white cloud.
3. **The room is sparse outside the rug** and the HUD is flat boxes. The bed and the wall
   are plain blocks, and the menu shows nothing but the same rug.
4. No real phone was measured, only an emulator (debug build, about 30 fps there).
5. Sounds are simple synthesized tones. They cover every input but have little character.
6. One room and one boss. There is no harder mode after the first win except the daily run.
7. Dated daily boards on Steam are tested with a fake only (app id 480 is never written to).

## Next

1. Hand playtest on a phone and on a Steam Deck; tune waves, prices and the free set.
2. Harder modifiers after a win (more hp, fewer coins, a second door) with more stars.
3. Crowd readability: calmer effects in late waves, outline or rim per bug kind.
4. Real purchase test on Google Play, StoreKit for iOS, a run on real phones (`docs/mobile.md`).
5. Second room (kitchen: tiles, crumbs, a cockroach boss) to prove rooms are data.
6. Achievements and stats with the real names once the Steam app exists; run
   `tools\steam_check.cmd` then.

## Needs the owner

Store accounts, app ids, prices, store pages, the wishlist link (the button shows a note
until `GameConfig` has a store address), real purchases on a test account. See
`docs/release.md`.
