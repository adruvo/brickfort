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
| 4b. Quality round | no new content: readable late waves, a shop and a shelf that can be scanned, one lane for messages, rooms in order, a surprise box worth buying | done |
| 5. Fifth room | a room, 2 bugs and a boss, 3 toys, 9 stickers, 15 puzzle boxes, sounds with character, a person plays every room | next |
| 6. Release | balance from real players, store pages, real phones and Steam Deck, demo festival build | |

## Done in milestone 4

- The first hour is designed and measured: gentle first waves, Teddy's parcel after a lost run,
  a reason and one thing to try on the results screen. The median new player (a short sighted
  bot) wins in run 4 instead of run 10.
- Eleven puzzle boxes sharpened: building the longest way alone no longer solves them.
- The bathroom (a pipe as a shortcut, silverfish, woodlice, the centipede) and the attic (the
  toy box in the middle, fireflies, long-legs, the stag beetle).
- Modelling clay, the magnifying glass, the toy train; ten stickers; ten puzzle boxes; six
  achievements. Save version 7.
- The scripted playtest walks all four rooms, in English and Slovak, in three sizes.

## Done in the quality round

Played from an empty save as a new player first (`tools\autoplay.cmd 540x960 first`), then
fixed in the order of what hurt most:

- The shop shows only toys the player has, with a big picture and a big price. No grey tiles.
- The length of the bugs' way, the one number a maze is about, stands in the top bar and shows
  the change while a brick is held.
- Messages, tips and the boss have a lane of their own on the tray. Nothing covers the rug.
- The shelf has pictures. The results update after something was bought there.
- The ladder and the endless run appear with the first win, not as locked rows before it.
- While a wave runs, bricks, toys and floor step back and the bugs are cut out like stickers.
- The surprise box throws bugs back the way they came, even a boss stumbles.
- The bedroom is the first room in difficulty too, and step 10 can be won.

## Known weak points (most important first)

1. **Nobody has played a whole run by hand.** The scripted playtest drives the first bricks
   and toys with real input events and then lets the bot build. The feel of dragging on a
   touch screen, the difficulty for a person and the difficulty order of the puzzle boxes are
   unproven; all balance numbers come from bots.
2. Where twenty toys stand close together in the attic they still hide the bugs behind them.
3. The kitchen is the hardest room for a new player, though it is the second one and easy for
   the careful bots (`docs/testing.md`, careers).
4. The results of the first run name an achievement without saying what it was for.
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
