# Plan

## Done in the first playable (2026-12-12)

- The bedroom run: 20 waves, 5 toys with 2 upgrades, ants, spiders, dust bunnies (split),
  beetles (armor), wasps (fly), the ant queen, 12 stickers, 11 brick shapes, 3 special studs.
- Deterministic sim in `src/sim` with a bot; a headless balance test.
- Maze building with ghost, path length preview, refusal with a reason, turn, cancel.
- Portrait and landscape from one layout; mouse, touch, keyboard and gamepad.
- Toy shelf (stars unlock toys, studs, stickers), daily run with a leaderboard through
  `Platform.backend`, save and continue in the middle of a run.
- Free / demo gating through `Entitlements`, the full game screen after a win.
- Procedural meshes, shaders, sounds and music. English and Slovak.
- Lint, 278 tests, 100% class coverage, scripted playtest with a win and a loss, bench.

## Known weak points (most important first)

1. **Nobody has played a whole run by hand.** The scripted playtest drives the first
   bricks and toys with real input events and then lets the bot build. The feel of
   dragging on a real touch screen, the difficulty for a person and the length of a run
   are unproven. The free toy set is hard: the bot never wins with it (it reaches waves
   13 to 19) and wins 2 of 10 with every free unlock.
2. **Bugs are small and samey at phone size.** Ants read as a dark line, which is right,
   but spiders, dustlings and ants are hard to tell apart in portrait, health bars pile up
   in a crowd, and the queen does not look like a boss fight.
3. **The landscape tray is half empty and the HUD is plain.** It works and reads, but it
   is flat boxes; there are no icons for stickers taken, no wave preview (which bugs come
   next), no damage numbers and no stats for a toy before buying.
4. Phones were not measured. The frame time is from a desktop PC only.
5. The daily leaderboard is one board; days are told apart only by the local best. Steam
   needs one board per day or a score that carries the date.
6. Sounds are simple synthesized tones. They cover every input but have little character.
7. Wasps ignore the maze, and only soldiers and the water pistol hit them in the free set.

## Next

1. Hand playtest on a phone and on a Steam Deck; tune waves, prices and the free set.
2. Wave preview in the tray, sticker strip, toy info card, floating coin numbers.
3. Bigger, more distinct bugs; a real boss entrance; brick colors that mean something.
4. Android export preset (exclude `addons/godotsteam`), haptics for the brick click.
5. Second room (kitchen: tiles, crumbs, a cockroach boss) to prove rooms are data.
6. Achievements and stats with the real names once the Steam app exists; run
   `tools\steam_check.cmd` then.

## Needs the owner

Store accounts, app ids, prices, store pages, the wishlist link (the button shows a note
until `GameConfig` has a store address), real purchases on a test account. See
`docs/release.md`.
