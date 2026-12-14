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
| 5. Fifth room | the garden with an ending, 2 bugs and a boss, 3 toys, 9 stickers, 15 puzzle boxes, sounds with character | done |
| 6. Release | a person plays every room, balance from real players, store pages, real phones and Steam Deck, demo festival build | next |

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

## Done in milestone 5

- The garden: the toy box on a wagon that rolls on after every third wave, so a maze has to
  work for three places. Earwigs walk ahead of it, caterpillars turn into butterflies, the dung
  beetle kicks the wagon in the middle of the wave.
- An ending (the house in the evening) and what comes after it: golden windows for step 5 of
  every room, a golden star at the toy box for all five.
- The paint pot, the nesting doll and the hungry frog, nine stickers, fifteen puzzle boxes, four
  achievements.
- Every toy, bug family and boss has its own sound, made in code, with a fixed peak. No new music.
- Toys in front of a bug duck until it has passed, so dense toys no longer hide the bugs.
- The results and the achievements page say what an achievement was for.
- The kitchen is no longer easier than the bedroom on the upper steps.

## Known weak points (most important first)

1. **Nobody has played a whole run by hand.** The scripted playtest drives the first bricks
   and toys with real input events and then lets the bot build. The feel of dragging on a
   touch screen, the difficulty for a person and the difficulty order of the puzzle boxes are
   unproven; all balance numbers come from bots.
2. Nobody has judged the sounds by ear on a phone speaker. Tests check peak, silence at the end
   and that all of them differ.
3. The garden asks for planning that the bots do only roughly: a person may find it much easier
   or much harder than the numbers say.
4. No real phone was measured, only an emulator (debug build).
5. Dated boards on Steam are tested with a fake only (app id 480 is never written to).

## Also open

- Music beyond the music box loop waits for the owner.
- Real purchase test on Google Play, StoreKit for iOS, a run on real phones (`docs/mobile.md`).
- The 35 achievements and the five endless boards have to be created in Steamworks once the
  app exists (`docs/release.md`); run `tools\steam_check.cmd` then.

## Needs the owner

Store accounts, app ids, prices, store pages, the wishlist link (the button shows a note
until `GameConfig` has a store address), real purchases on a test account. See
`docs/release.md`.
