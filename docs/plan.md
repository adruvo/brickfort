# Plan

## Target: 1.0

5 rooms with 5 bosses, 14 toys with 2 exclusive branches each, 19 bugs, 45 stickers, a 10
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
| 4. Third and fourth room | the bathroom and the attic, 4 bugs, 2 bosses, 3 toys, 10 stickers, 10 puzzle boxes; a first hour that teaches | done |
| 5. Fifth room | a room, 2 bugs and a boss, 3 toys, 9 stickers, 15 puzzle boxes, sounds with character, a person plays every room | next |
| 6. Release | balance from real players, store pages, real phones and Steam Deck, demo festival build | |

## Done in milestone 4

- The first hour is designed and measured: gentle first waves, Teddy's parcel after a lost run,
  a reason and one thing to try on the results screen. The median new player (a short sighted
  bot) wins in run 4 instead of run 10.
- Eleven puzzle boxes sharpened: building the longest way alone no longer solves them.
- The surprise box swallows one big bug whole and pays four times its coins.
- The bathroom (a pipe as a shortcut, silverfish, woodlice, the centipede) and the attic (the
  toy box in the middle, fireflies, long-legs, the stag beetle).
- Modelling clay, the magnifying glass, the toy train; ten stickers; ten puzzle boxes; six
  achievements. Save version 7.
- The scripted playtest walks all four rooms, in English and Slovak, in three sizes.

## Known weak points (most important first)

1. **Nobody has played a whole run by hand.** The scripted playtest drives the first bricks
   and toys with real input events and then lets the bot build. The feel of dragging on a
   touch screen, the difficulty for a person and the difficulty order of the puzzle boxes are
   unproven; all balance numbers come from bots.
2. The bedroom is harder than the rooms behind it for the careful bots (83 and 72% at the
   normal step, the others 84 to 100%). The ant queen decides it.
3. Step 10 of the ladder is practically unwinnable for the bots (0 to 2%).
4. The surprise box makes no measurable difference for the win rate of the bots.
5. No real phone was measured, only an emulator (debug build).
6. Sounds are simple synthesized tones. They cover every input but have little character.
7. Dated boards on Steam are tested with a fake only (app id 480 is never written to).

## Also open

- Real purchase test on Google Play, StoreKit for iOS, a run on real phones (`docs/mobile.md`).
- The 31 achievements and the four endless boards have to be created in Steamworks once the
  app exists (`docs/release.md`); run `tools\steam_check.cmd` then.

## Needs the owner

Store accounts, app ids, prices, store pages, the wishlist link (the button shows a note
until `GameConfig` has a store address), real purchases on a test account. See
`docs/release.md`.
