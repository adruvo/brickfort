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
| 5b. Release candidate 0.9.0 | release audit: accessibility, gamepad prompts, credits, save robustness, frame cap on phones, daily toy box, five long-term achievements | done |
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

## Done in the release candidate (0.9.0)

The whole game was played by the scripted playtest as a veteran (`play`) and a new player
(`first`), and checked against what a Steam buyer and a phone player expect from a release:

- Settings: text and interface size (80 to 150%), flashing effects (the white hit flash of the
  bugs), a color-safe palette that now reaches the health bars (orange to blue), a battery
  saver on phones, credits with the licenses the engine, the font and GodotSteam ask for.
- Gamepad prompts with the labels of the pad in the hand: Xbox, PlayStation, Nintendo and the
  Steam Deck (Steam's `SteamDeck=1` wins over the name of the pad).
- Phones draw at most 60 frames a second (30 with the battery saver), every device 30 while the
  pause menu is open. The bench has a phone profile (`tools\bench.cmd 300 phone`).
- Save robustness: a test puts garbage into every key and every key one level down, cuts a
  saved run in pieces and reads all of it the way the menu and a new run do.
- Depth after the ending: the daily run has a toy box of the day (six toys) and a twist, so it
  asks for a different maze every day; five achievements for weeks of play (wave 20 in the
  endless run, ten endless waves in every room, a daily win, 20 dailies, 5 weeklies).
- The demo's "get the full game" button opens the Steam page of `GameConfig.FULL_GAME_APP_ID`
  or `GameConfig.STORE_URL` once they are set, and says the page comes soon until then.
- Endless results name the wave to beat, the next endless achievement and a toy and a
  sticker to try (`EndlessGoal`).
- The end of the story offers the credits; closed rooms carry a lock; achievements on the
  results stand in two even columns.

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
6. No real gamepad or Steam Deck was held: the pad labels follow the name the driver
   reports, tested with names only.
7. The marble cannon is still a weak favourite for the bots (`docs/testing.md`); the top
   got its own job (through armor, a slowing whirl) and is a pick now.
8. The credits name the studio as "Adruvo" and the art as made in code; the owner should
   check the wording before the store pages go up.

## Also open

- Music beyond the music box loop waits for the owner.
- Real purchase test on Google Play, StoreKit for iOS, a run on real phones (`docs/mobile.md`).
- The 40 achievements and the five endless boards have to be created in Steamworks once the
  app exists (`docs/release.md`); run `tools\steam_check.cmd` then.

## Needs the owner

Store accounts, app ids, prices, store pages, the wishlist link (the demo button shows a
note until `GameConfig.FULL_GAME_APP_ID` or `GameConfig.STORE_URL` is set), real purchases on a test account. See
`docs/release.md`.
