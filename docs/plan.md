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
| 3. Reasons to return | endless mode after a win, 15 puzzle boxes, weekly run with a fixed set of rules, achievements | next |
| 4. Third room | the garden shed or the bathroom with an own rule, 2 bugs and a boss, 3 toys, 8 stickers | |
| 5. Fourth and fifth room | 2 rooms, 4 bugs, 2 bosses, 3 toys, 11 stickers, 25 puzzle boxes | |
| 6. Release | balance from real players, store pages, real phones and Steam Deck, demo festival build | |

## Done in milestone 2

- Two exclusive upgrade branches for each toy: other behaviour, other look, one choice.
- Spinning top, drum and surprise box: 8 toys. 26 stickers, most of them rules.
- The kitchen: conveyor belts that turn around, roaches, fruit flies, snails, the roach king.
- Room select with progress and ten difficulty steps per room. The demo stops at step 2.
- 1x, 2x and 3x speed, outlines, shared health bars, calmer effects in crowds, statistics.
- Save version 5 with the progress per room. Old saves and runs in progress carry over.
- Hit-stop can no longer leave the game in slow motion; tested together with the speed button.

## Known weak points (most important first)

1. **Nobody has played a whole run by hand.** The scripted playtest drives the first bricks
   and toys with real input events and then lets the bot build. The feel of dragging on a
   touch screen and the difficulty for a person are unproven; all balance numbers come from
   one greedy bot (`docs/testing.md`).
2. The ladder is not perfectly even: for the bot step 7 is no harder than step 6 in the
   bedroom. A person may feel that differently.
3. No real phone was measured, only an emulator (debug build).
4. Dust bunnies still overlap a lot where a slow holds a whole wave on two cells.
5. Sounds are simple synthesized tones. They cover every input but have little character.
6. Dated daily boards on Steam are tested with a fake only (app id 480 is never written to).

## Also open

- Real purchase test on Google Play, StoreKit for iOS, a run on real phones (`docs/mobile.md`).
- Achievements and stats with the real names once the Steam app exists; run
  `tools\steam_check.cmd` then.

## Needs the owner

Store accounts, app ids, prices, store pages, the wishlist link (the button shows a note
until `GameConfig` has a store address), real purchases on a test account. See
`docs/release.md`.
