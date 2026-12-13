# Plan

## Target: 1.0

5 rooms with 5 bosses, 14 toys with 2 exclusive branches each, 16 bugs, 45 stickers, a 10
step difficulty ladder per room, 40 puzzle boxes, endless, daily and weekly runs. 14.99 USD
on Steam with a free demo, free with one unlock on phones. Own designs only: genre
conventions are fine, levels, names and art of other games are not.

Not planned for 1.0: online co-op, a story campaign, Steam Workshop.

## Roadmap

| Milestone | Content | State |
| --- | --- | --- |
| 1. One room | the bedroom, 5 toys, the ant queen, toy shelf, daily run | done |
| 2. Run variance | 2 branches per toy, 26 stickers with rules, the kitchen, the ladder, 3 toys, statistics, 3x speed | done |
| 3. Reasons to return | endless mode after a win, 15 puzzle boxes, weekly run with a fixed set of rules, achievements, a ladder that falls steadily | done |
| 4. Third room | the garden shed or the bathroom with an own rule, 2 bugs and a boss, 3 toys, 8 stickers | next |
| 5. Fourth and fifth room | 2 rooms, 4 bugs, 2 bosses, 3 toys, 11 stickers, 25 puzzle boxes | |
| 6. Release | balance from real players, store pages, real phones and Steam Deck, demo festival build | |

## Done in milestone 3

- Balance on 64 runs per step, room and bot with two bots that build differently. The ladder
  falls without a step back in both rooms, and two weaker bots watch that the normal game
  stays fair (`docs/testing.md`).
- The surprise box has a job: it breaks shells, ignores armor and takes a share of the
  health, so it belongs next to other toys against beetles, snails and champions.
- Dust bunnies, beetles and snails walk in two lanes and queue instead of piling up.
- Endless run per room with a local list, a weekly run with rule twists, 25 achievements,
  15 puzzle boxes with hints and instant retry.
- A main menu with one big card that always starts the next goal.
- Save version 6. Old saves and runs in progress carry over.

## Known weak points (most important first)

1. **Nobody has played a whole run by hand.** The scripted playtest drives the first bricks
   and toys with real input events and then lets the bot build. The feel of dragging on a
   touch screen, the difficulty for a person and the difficulty order of the puzzle boxes are
   unproven; all balance numbers come from bots.
2. The puzzle boxes are proven solvable and proven not trivial, but not that the intended
   idea is the only way to solve them.
3. The top two steps of the ladder are nearly unwinnable for the bots (0 to 5%).
4. No real phone was measured, only an emulator (debug build).
5. Sounds are simple synthesized tones. They cover every input but have little character.
6. Dated boards on Steam are tested with a fake only (app id 480 is never written to).

## Also open

- Real purchase test on Google Play, StoreKit for iOS, a run on real phones (`docs/mobile.md`).
- The 25 achievements and the two endless boards have to be created in Steamworks once the
  app exists (`docs/release.md`); run `tools\steam_check.cmd` then.

## Needs the owner

Store accounts, app ids, prices, store pages, the wishlist link (the button shows a note
until `GameConfig` has a store address), real purchases on a test account. See
`docs/release.md`.
