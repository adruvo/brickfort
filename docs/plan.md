# Plan

## Target: 1.0

5 rooms with 5 bosses, 14 toys with 2 exclusive branches each, 19 bugs, 30 stickers, a 10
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
| 5c. Polish 0.9.1 | stickers balanced on 2200 bot runs, the top against flyers, readable building, rewarding moments | done |
| 5d. Polish 0.9.2 | moments checked frame by frame, dressed rooms, slingshot and snowball roles, top guards the box | done |
| 5e. Polish 0.9.3 | fresh-eyes audit of the first 30 minutes: marked entries, a wave bar, portrait rooms dressed | done |
| 5f. Polish 0.9.4 | the rest of the audit: a filled portrait tray, pops that read in a crowd, sounds measured and de-spammed, a shut door, short reasons | done |
| 5g. Polish 0.9.5 | audit of the late game and the pages around it: stickers that wrap, a shelf a pad can read, a demo end with pictures, a pause that says where you are and restarts | done |
| 5h. Polish 0.9.6 | the leftovers of the 0.9.5 audit: no tray behind the results, a rooms tile that counts rooms, room names on one line | done |
| 5i. Polish 0.9.7 | one kind of hand at a time: fingers only in portrait, a gamepad only on the Deck, every page in Slovak | done |
| 5j. Look 0.10.0 | the visual round: readable crowds, materials and light, rooms with walls, living toys, menus made of bricks | done |
| 5k. Look 0.11.0 | the play view gets the room of the menu, bugs that stay apart, moments to remember, a tray without blank paper, a run won by gamepad | done |
| 5l. Look 0.12.0 | portrait shows the room, the tray is furniture of the room, bugs in a row are single bugs, night after a loss, results with pictures | done |
| 5m. Calm 0.12.1 | no screen shake, the camera stands still while a wave runs | done |
| 5n. Look 0.13.0 | toys with names and a card before a coin is spent, bugs told apart on a phone, a lost room that shows what went wrong, a wave note that helps | done |
| 5o. Calm and names 0.14.0 | the side tray names every toy and says what helps against a bug, no bug walks unseen, nothing large moves without a reason | done |
| 5p. The first ten minutes 0.15.0 | full first waves with luggage, flicks of the player, heaps as numbers, a puzzle page that says what is next, one speed control, faster sim and drawing | done |
| 5q. Night in the room 0.16.0 | one look for the whole game: rooms after dark, old toys, real insects, a sober interface; endless with room to breathe | done |
| 5r. Music and bets 0.17.0 | own music in layers for every room, dares and keepsakes, a calm tray, a real toy shelf, woven rugs, toys with outlines of their own | done |
| 5s. A reason to go on 0.18.0 | the long night, dares that are bets, a crowd that can be read, toys with names, strings without noise | done |
| 5t. Few and strong 0.19.0 | twelve toys in an endless run and finished ones that join, brick colors that can be told apart in a crowd, a phone screen that shows what is touched, frames as fast as in 0.17.0 | done |
| 5u. The maze has to move 0.21.0 | a brick can be lifted, the woodworm gnaws at thin walls, a moving thing in the bedroom, the bathroom and the attic | done |
| 5v. Tonight's cards 0.20.0 | waves 7 to 19 are dealt from cards, a choice of two before four of them, a guest in the middle of a run; the dares went into it | done |
| 5w. Toys that act together 0.23.0 | six toys taken along, five pairs of toys that do something together, four ways to win that are about equally good | done |
| 5x. A longer road 0.22.0 | toys before the ending, a first win that opens less at once, deeds, a short night: `docs/road.md` | done |
| 5y. Finish 0.24.0 | a long night with a reason of its own, promises about toys, nobody waits long, bugs that can be told apart in every room | done |
| 5z. Proof 0.25.0 | one system of rules, layers checked by a test, stickers that all ask something, measures | done |
| 5aa. The second half 0.26.0 | goals that come milder after two losses, keys for every win, promises as an offer, a kit page that warns | done |
| 5ab. Things after the ending 0.27.0 | a cellar with water that moves, four bugs and two guests that arrive one by one, a second boss for every old room: `docs/second-half.md` | done |
| 5ac. Bosses that ask 0.30.0 | a moment and an answer in every boss fight: `docs/bosses.md` | done |
| 5ad. Hours five to twelve 0.31.0 | whims of the house that make the usual floor wrong: `docs/late-game.md` | done |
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

## Done in 0.9.1

- Stickers are measured as a randomized test: the bots pick at random and the runs that took a
  sticker are compared with the runs that were offered it and took another one
  (`tools\balance.cmd 96 stickers rooms step-4`, 75 to 230 picks per sticker instead of 1 to 8).
  Fly paper and the album were always worth it and were trimmed; ten stickers that lost to the
  other offers got stronger (numbers in `docs/testing.md`).
- The spinning top was the one toy that cost the bots in the bedroom. Its whirl now catches low
  flyers at half strength: as the favourite of the bots it wins 45 / 44% of the bedroom runs
  at step 3 (was 34 / 23).
- Building reads better on the light rugs: the reach of a toy is a circle with a dark rim and
  turning dashes, the chevrons of the way have a dark edge, shots in flight cast a spot on the
  floor, the corners of the room view are a little darker.
- Moments: an upgraded toy hops and turns under a golden beam with three glass notes, a boss
  arrives with drums, a red ring at its door and a short narrowing of the view, a felled boss
  stops time for a fifth of a second and throws confetti, a cleared wave throws confetti over
  the toy box (and a chord after a boss), each bug pop leaves a light puff. In the closing
  scene every window rings its own note, golden ones sparkle, fireflies drift and the camera
  comes closer.
- Bench unchanged: desktop 4.3 ms average (was 4.2), phone profile 5.6 ms busy per 16.7 ms
  frame (was 5.7), 231 draw calls.

## Done in 0.9.2

- The moments were recorded frame by frame (`tools\autoplay.cmd 1920x1080 moments`, every
  second frame at a fixed 60 fps) and judged. The confetti was a half second puff of tiny dots:
  it is now paper cards that tumble and flutter down for two seconds. The boss drums came at
  the start of the wave, five seconds before the boss: the sim now says when a boss steps on
  the rug (`BOSS_IN`) and the drums, the red ring and the shake come then. The golden beam of
  an upgrade lay flat across the bricks in landscape: an upgrade now throws golden flakes.
- Each room has a second layer of things off the rug (`RoomDressing`): slippers, a rocket,
  story books and a xylophone in the bedroom, a shopping bag, a rolling pin, plates and a cat
  bowl in the kitchen, a boat, a puddle, stacking cups and a toothbrush cup in the bathroom,
  old books, a tin drum, a spool and a lamp in the attic, mushrooms, a pinwheel and a sandal in
  the garden. All of them stay off the rug and low near the camera.
- The slingshot hits the other big bugs 50% harder as well; the snowball grows faster and
  reads as the sticker for crowds. Both are now inside the noise of the sticker study.
- The spinning top guards the toy box against flyers (75% strength on low flyers, the bot
  places it on the last third of the flyer lines): the spreading bot wins 53% of the bedroom
  runs with it as the favourite (was 45%).

## Done in 0.9.3

A fresh-eyes audit: the first half hour of a new player (`tools\autoplay.cmd WxH first`, career
of 32 novice bots: first win median run 3, 80% by run 4) and the veteran run with the endless run
(`play`), at 1920x1080 and 540x960. The ten worst things found, worst first:

1. Nothing showed where the bugs come in. The bed, the bathtub and the door they come from sit
   behind the tray or the top bar, so the chevrons just started at the edge. **Fixed:** a red
   ring with a dark rim and an arrow that nudges onto the rug marks every open entry
   (`EntryLayer`); a door that opens later pops in, and the marker steps back during a wave.
2. During a wave the top of the tray was an empty block and the only progress was a grey,
   disabled "Bugs left" button. **Fixed:** the lane shows "Wave 8: 34 bugs left" with a golden
   bar that empties as the wave is cleared. Only a short banner, a bad status or the boss bar
   win over it; tips wait. The grey button that repeated the count is gone during a wave (a
   puzzle box keeps it as the retry button), and the bugs still left in the wave fill its room
   as big cards ("Left in this wave", was "Bugs now" for counts that included the bugs still to
   come).
3. In portrait the room props were cut in half by the screen edge and the rooms looked bare.
   **Fixed:** each room has a portrait set of small things (blocks, a car, crayons, apples, a
   shampoo bottle, buttons, mushrooms...) in the two strips beside the rug, |x| above 6.7, so no
   cell and no part of the rug border is covered.
4. The gap under the bedroom door is a black slot under the top bar until the door opens.
   **Fixed in 0.9.4:** the door is shut (the gap has its color) until bugs come through it.
5. "Bugs now" counted the bugs still to come as well; it is now "Left in this wave" (fixed with 2).
6. In portrait the tray had an empty band with a small bug card during a wave; the big cards
   fill it now (with 2). **Fixed in 0.9.4:** the build phase too; the cards grow to the height the
   tray leaves free.
7. A lost first run shows four stars and a score; it reads as a reward, which is intended,
   but the reason line is long. **Fixed in 0.9.4:** one line at 1280x800 (four reasons shortened).
8. Effects of a kill in a crowd are small at 540x960 (the calm factor lowers them on purpose).
   **Fixed in 0.9.4:** see below.
9. The pace of the first room is fine by the numbers (first win in run 3); nobody has felt it.
   **Measured in 0.9.4,** not changed: see below.
10. Sounds were not judged by ear (see weak point 2 below). **Measured and fixed in 0.9.4.**

Each change was recorded in motion (`moments` now also saves the entry marker while building
and as the wave starts) and compared before / after at 1920x1080, 1280x800 and 540x960. Bench
on the same PC, before / after: desktop 4.56 / 3.21 ms average, phone profile 5.56 / 4.98 ms busy
per 16.7 ms frame, 234 / 242 draw calls on the desktop (two markers, the portrait set).

## Done in 0.9.4

The rest of the 0.9.3 audit (items 4 to 10), in the order of what they cost a player:

- Portrait tray: the strip of the next wave had a slim row over an empty band in the build
  phase. In portrait `GameHud` now works out the height the tray leaves free (from the fixed
  tray height, never from the column, which once let big cards push the start button out of a
  puzzle box) and `WaveStrip` grows its cards to fill it. In the build phase the band is low, so
  the cards lie on their side there and get the size of the wave cards (about 210 pixels).
- Pops in a crowd: at 540x960 a full rug cut a pop to one bit and a faint puff, and the hits of
  every toy took the pooled pieces before they were seen. Pops have pools of their own now
  (`FxLayer.pop`), never fall under 70% however full the rug is, and on a phone their pieces
  are bigger and the puff wider and brighter. The hits around them stay calm.
- Sounds by numbers (`-- --sfx-probe`): no sound clips (loudest 0.74, the mix of 50 pops stays
  under -4.7 dB, nothing reaches the -1 dB limiter), but a busy second at 3x asked for 304
  sounds, started 103 (14 in the busiest 100 ms) and the eight players cut 55 of them off
  early, the pop of a boss too. `SfxGate` now gives the fight five starts per 100 ms (at most
  three for shots and hits, so pops find room) and `Audio` takes a free player first and never
  cuts a moment: 45 starts, at most 5 per 100 ms, nothing cut off. Chained sounds (win, lose,
  sticker, bark, belts) ended on a cut note; their notes now overlap and the last rings out.
- The bedroom door is shut until bugs come through it; the black slot under the top bar read as
  an entry from the first wave on.
- The reasons of a lost run are shorter (way, boss, flyers, earwigs): one line at 1280x800.
- Pace of the first room (`tools/pace.gd`, 16 novice runs at 1x): waves 1 to 4 last 12 to 15
  seconds, the first pop comes after 5 to 8 seconds (the walk to the first toys), the longest
  stretch without a pop is 5 to 7 seconds; waves 9 and 10 last 41 and 55 seconds. Nothing
  drags long enough to change the catalogs for it; it waits for a person to feel it.

Recorded before / after at 1920x1080, 1280x800 and 540x960 (`first`), the pops in a crowd in
motion (`moments` records `<room>_crowd_pops` now) at 540x960 and 1920x1080. Bench on the same
PC, before / after: desktop 3.23 / 3.36 ms average, phone profile 4.28 / 4.28 ms busy per
16.7 ms frame, 244 / 239 draw calls on the desktop.

## Done in 0.9.5

A fresh audit of what the earlier ones skipped: the late game (the garden boss and its ending,
a weekly run, endless past wave 30), the pages of a long-played save (rooms, challenges with
the toy box of the day, shelf, achievements, puzzles), the pause and its settings, and the end
of the demo with the store button before a store page exists. New walk:
`tools\autoplay.cmd WxH endgame` (`tools/playtest_endgame.gd`), with the garden boss arriving
and the endless crowd recorded in motion. The ten worst things, worst first:

1. In an endless run the stickers stood in one row; at 16 stickers the row pushed the tray over
   a third of the rug (an entry marker and the right side of the maze hidden, at 1920x1080 and
   1280x800). **Fixed:** the stickers wrap into rows and get smaller past ten; the tray keeps its
   width (`GameHud.tray_width()`, tested with 20 stickers).
2. With everything owned (or too dear) the shelf rows take no focus, so keyboard and pad could
   not scroll the list at all. **Fixed:** up and down scroll when no row takes the focus.
3. The end of the demo was a wall of text. **Fixed:** the full game screen shows the four
   locked rooms as real pictures with their names.
4. The pause said "Paused" and nothing else, and a run could only be started over through the
   menu. **Fixed:** a line with room, kind of run, step and wave, and "Restart run" (asks first;
   not in puzzle boxes, which have their retry).
5. Earned and open achievements differed only by the tint of the cup. **Fixed:** earned rows
   have a golden frame and a green tick.
6. The results showed at most 14 stars while the line under them said +18 or +30. **Fixed:** the
   rest stands beside the row as "+4".
7. The room cards changed size when switching between 20 waves and Endless. **Fixed:** the
   ladder and the endless box have one height; the endless list has its heading. The names of
   the attic and the garden still sat 5 pixels higher (their rule is a line longer). **Fixed in
   0.9.6.**
8. Behind the results the tray still shows the next wave and a grey "Bugs left: 0". **Fixed in
   0.9.6.**
9. The menu tile of the rooms says "Best wave: 20" for a player who won everything. **Fixed in
   0.9.6.**
10. The store button of the demo shows a note until `GameConfig.FULL_GAME_APP_ID` or
    `STORE_URL` is set. Waits for the owner.

The garden boss, the weekly twists in the tray and the pause, and endless wave 31 with about
100 bugs read well; nothing changed there.

## Done in 0.9.6

The three small things the 0.9.5 audit left open, checked in the `endgame` walk at 1920x1080,
1280x800 and 540x960 before and after:

- The tray of a finished run (the next wave, "Bugs left: 0", the shop) showed through the dimmed
  results. It fades away when the run ends (`GameHud.close_tray()`), for the house, the results
  and a solved puzzle box; the top bar stays as the score of the run.
- The rooms tile of the menu said "Best wave: 20" to a player who had won every room, the same
  number after every won ladder. It says "Best wave: N" until the first win, then "Rooms won:
  3/5" (the demo counts its own room only, `MetaProgress.rooms_won`), and once every room is won
  the farthest endless wave ("Endless: wave 26").
- A longer rule under a room took height from its picture, so the names of the attic and the
  garden stood higher than the others. Every card keeps room for the lines of the longest rule
  (`RoomCard.hold_lines`), so pictures and names line up at every size.

## Why the next passes are about the maze

An audit of 0.18.0 found the content large and the runs alike: the waves of a room are the same every time, a
brick that lies stays for the whole run, and in every room about fifteen waves pass without anything new. The
milestones 5u to 5y answer that, in this order.

## Done in 0.31.0: the house has whims

- **Four whims after the ending**, three of them against a habit of every good floor (the quarrel, the moonlight, the scent), and a gentle one, the biscuit. A new one
  sleeps until wave 11 and turns the floor over half way, with three lifts for free. Then two at once, and in the long nights: `docs/late-game.md`.
- **Every card fits its box**: a test measures every pair, guest, boss, evening card and the words after a loss in both languages on two phones.
- **The first evening of a late bug** is in the second half of a run, where a long evening had nothing new.
- **Not reached**: waits over 20 minutes and somebody new between hours eight and twelve. See the hand-over.

### Hand-over: Brickfort rests after 0.31.0

What is open, the most worth for a player first:

1. **Nobody new between hours eight and twelve, and waits that are too long.** Twelve careers of twelve hours: a novice still waits longer than 20
   minutes about five times (31 at most), a good player six or seven times (44 at most), mostly in long nights without a stranger and in
   runs of the ladder after hour ten. The dragonfly, the stick insect and the ant lion are designed in `docs/late-game.md`, not built.
2. **A person has to play it.** Every number here comes from bots. Whether a whim is fun, and whether a wake-up in wave 11 feels fair, no bot says.
3. **The biscuit does not ask for another floor**: the usual one wins with it as often. It needs a sharper idea or a successor.
4. **Novices and a whim that is awake from the start**: quarrel 0%, moonlight 7%, scent 13%. Met on the road, where it wakes half way and comes softer
   after losses, they win 31%.
5. **A crash seen once in a long balance run** (a segmentation fault, before 0.31.0). Keep the log and the seed if it comes again.
6. **Real phones and a Steam Deck** were never measured, only their settings on a desktop.
7. **The shop window** (capsule, trailer, pictures, a demo of two rooms) is finished but not landed: branch `parked/shop-window`, one commit on 0.30.0, only in the
   local repository. Its pictures have to be made again when the game is finished.

Decisions for the owner: whether the kitchen opens for free, and the release itself.

## Done in 0.30.0: bosses that ask something

- **A moment in every boss fight**: the boss gathers itself in a golden ring, a flick spoils it and throws it on its back, where
  every hit counts three times. Eleven bosses, eleven answers: `docs/bosses.md`. The answer never costs a flick.
- **The page after a lost run** names the boss, how often its moment passed and what to do about it.
- **Novices**: a gold pennant on the toy the floor lacks, and two gifts packed for the attic and the cellar. 21, 23 and 23% in the
  garden, the attic and the cellar (17, 10 and 17% before).
- **Known weakness**: a fight still takes one to three minutes at 1x.

## Done in 0.29.0

- **Water that reads as water** in the cellar: a teal sheet with ripples and a bright shore, rings around everything that
  stands in it, a sign over every silent toy, and the next tide marked on the floor before it comes.
- **A stone floor** with grates, a gutter and puddles under the first waves.
- **A stranger in the long night**: somebody this player has not met yet comes to the third room. `docs/night.md`.
- **`landlubbers`** instead of `waders`, a promise that chance kept too often.
- **Waves in which nothing falls for more than 12 seconds**, measured again for a player who calls (`tools/quiet.gd -- 8 call`):
  9 of 867, six of them fights with a boss, the longest 78 seconds with the roach king.
- **Known weakness**: after hour eight nobody new comes any more. `docs/road.md`.

## Done in 0.28.0: clear heaps and small truths

- **Heaps.** Every body in a heap has a pale line, an even dark back and a softly lit floor under it, and one body
  stands for up to 24. Seven looks were laid side by side first; a rim or pale backs alone made it worse. Measured by the
  walk `heaps` (waves 10, 12, 14 and 17, kit of six, late bugs too, bodies only): 1 to 10% hard to see in every room at
  1280x800 and at 390x844; it fails from 12%. Before, five rooms had 8 to 14 and the water of the cellar 45. Where two
  dark bodies touch, up to a third of the seam is still lost. The older walk `grey`, which counts lines and floor at the
  edge of a body too, says 16 to 26%.
- **In the cellar** bugs wade higher and light the water around them; a puddle of jam is paler, hairs have a dark line.
- The launcher of the planes is lower and never wider than its cell; clay is slate instead of brown.
- **Calls** (`TdCall`) and waves that start by themselves. Bugs that run where no toy sees them were built, measured
  and taken out again: won runs got shorter than the ten minutes a run needs, even at 1.3 times the speed.
- Phones: nothing under 11 points, a board along the upper edge on its side; messages stay as long as they take to read.
- One bowed voice per room, so that at least -30 dB lie above 500 Hz (-39 before in the bedroom). Nobody has heard it.
- A frame of 304 bugs costs 2.6 ms instead of 2.4, of 332 bugs in the phone profile 4.5 instead of 3.7.

## Done in 0.27.0

- **The cellar**, a sixth place whose rule is the floor: water comes in and stands somewhere else every few waves. It opens
  after the ending. `docs/second-half.md`.
- **Four bugs and two guests** that nobody has met before the ending, one after the other.
- **A second boss for each old room.**
- **The kit page upright**: the row says what it means and is large enough to read on a phone.
- **Walks fail** when a picture is not the size that was asked for.

## Done in 0.26.0

- **The road reads the player**: after two losses of a kind the same goal comes milder, after two in a row something else.
  Every win gives a key, and 80 waves in a room turn its window golden. Numbers in `docs/road.md`.
- **Promises are an offer**, paid in advance, with new drawings; the ones that were hardly winnable are repaired or gone.
- **The kit page** shows for every bug of the room which packed toy answers it, and what the kit lacks. The four
  suggestions were judged in all five rooms (`docs/together.md`).
- **The second start** in a room has other waves than the first.
- **Checks that can fail**: the walk `first` stops when a page stays open, pictures of runs show six toys, the grey test fails above 28%.
- **Known weakness**: stretches without anything new are still up to about 45 minutes after the ending. That is for 0.27.0.

## Done in 0.25.0

- **One system of rules**: ladder, twists, cards, keepsakes, parcel and stickers are lists of the same 44 kinds of rules,
  joined in one place (`RunRules`). `docs/architecture.md`, "Rules".
- **Thirty stickers instead of 45**: the fifteen that only added strength are gone. A run that was saved with one gets 60
  coins for it.
- **Ladder steps 1, 6 and 9** were numbers and are about the cards now: only special cards, gifts only on the harder one,
  a second guest.
- **Layers**: `core` < `data` < `sim` < `profile` < the rest, checked by a test in CI. Setting up and booking a run moved
  out of the data into `src/profile`. A new toy touches four files besides its model and texts, also a test.
- **Out**: `ObjectPool` and the lobbies for co-op, which only their own tests used.
- **The skeleton key stays**: since the cards it has a question of its own (double gifts, but every wave without one costs).
- **Measured**: the way to the menu, one hour of memory, frames on High and with phone settings (`docs/testing.md`).
- **A new bug** touches six files at most besides its model and texts (it was ten), also a test.
- **Known weakness**: a new room still touches about twelve files, and no real phone was measured.

## Done in 0.24.0

- **The long night has its own reason**: the bugs know the toy that did the most in the last room and bring bottle caps
  against it; on the stairs there are two doors and two things. `docs/night.md`.
- **Four promises replaced** by ones about toys, numbers in `docs/road.md`.
- **Nobody waits longer than 30 minutes** for something new before the ending (eight novice bots).
- **Bugs can be told apart**: pale ones are dark on pale floors, crowds are calm shapes without stains and glare, legs step
  back behind bodies, and who walks over the bricks is dark with a pale line. The walk `grey` checks it in every room.
- **Every won run lasts 10 to 22 minutes**: garden and attic were too short, so their waves got longer pauses.
- **A slip of the thumb** no longer moves a brick, on every size of screen.
- **Known weakness**: whether people understand the caps without reading is unknown, only bots have played it.

## Done in 0.23.0

- **Six toys go along** into a run, chosen in one press from four suggestions or one by one. Nobody with six toys or
  fewer sees the page. On the phone the tray is one row, so the rug got room back. All of it is in `docs/together.md`.
- **Five pairs of toys do something together**: spark, painted track, fired pot, whip and catch. Each asks for a place in
  the maze, is seen and heard when it happens and is noted on the shelf once it was found.
- **Four ways to win** with a kit each: the long way, the killing corner, the wall, the hunters.
- **The first pair** can happen from the second run on, whichever toy is picked first.
- **The harder card** gives three times the gift instead of twice, so it is worth it for somebody who judges well.
- **Toy numbers**: planes weaker, the water pistol dearer; clay, train, paint, doll, surprise box and robot stronger. The album sticker gives 5% per kind of toy,
  because a kit has six. Three puzzle boxes got new health.
- **Known weakness**: the train and the doll are the weakest favourites, and nobody has seen yet whether people find all five pairs.

## Done in 0.22.0

- **The road** to the ending takes ten or eleven runs, all of it in `docs/road.md`: a toy after every run, chosen from
  two, keys that open the doors, a short night after the bathroom, a puzzle box on the way.
- **Promises**: fifteen, three in every room. The three of a room turn its window golden.
- **After the ending** ladder, promises, boxes and nights take turns, and a step of the ladder is won once for the house.
- **The menu** names three goals: this run, this evening, this month. Nothing of it runs out.
- **The bathroom** has a fourth drain and moves after wave 18 too, the first worm of an endless run comes a wave later,
  and a minimized window pauses the run.
- **Known weakness**: the first long night is one sitting of 35 to 40 minutes with nothing new in the middle.

## Done in 0.21.0

- **Bricks can be lifted**, from wave 4 on, with the toys on them: dragged, clicked, by finger or pad. The first one of
  a build phase is free, three when the room moved. All of it is in `docs/moving-maze.md`.
- **The woodworm** gnaws the brick out of the wall that costs it the most steps. The build phase shows which one, and it
  comes back to the hand.
- **The quiet rooms move**: the beach ball, the plug of the pipe, the trapdoors, always announced a wave before.
- **The health of the steps from 3 on** went up by what lifting is worth, and the attic got a little softer.
- **Known weakness**: a bot that never lifts does not play like a person who does not know about it; how fast people
  find the gesture nobody has seen yet.

## Done in 0.20.0

- **Tonight's cards**, all in `docs/cards.md`: waves 7 to 19 are dealt by the seed, two cards lie on the table before
  waves 8, 11, 14 and 17, and one of four guests comes in wave 10 or 13. Eight special cards and four guests, each
  with a rule that asks for another way to build. Two runs of a room share 8% of these waves in the same place.
- **The dares are gone.** They asked for the same bet without changing what the player does.
- **A room that was never won** is dealt more gently: one hard card in the whole run, late, and the plainer card always
  lies first. A new player who picks blind wins as often as before the cards.
- **A hole can be shut** when the wave comes through two doors, for half the gift.
- **Cut from the audit**: the carrier (moving day and the woodworm are the same thought) and the weaver that closes a
  passage (she goes over the walls). Why: `docs/cards.md`, "Changed against the audit".

## Done in 0.19.0

- **Few toys, strong ones** in an endless run: `docs/gdd.md`, "Endless run". The bots clear as many waves as before.
- **Brick colors.** In a crowded wave the bricks step back in brightness only; the six colors stay apart, also for a
  red-green blind eye. Three stickers ask for red, blue and yellow bricks, so this is a rule and not only a look.
- **An upright phone.** The speed stands where the start button was, the bugs left are one slim row instead of three
  large pictures, the niches never move between building and a wave, and a steeper camera makes the rug taller.
- **Speed.** The slower desktop of 0.18.0 could not be found again: see "Bench" in `docs/testing.md`.
- **The long night that printed nothing** in a balance run of 0.18.0: the process had ended before its first line and
  the script around it threw the exit code away. It was not found again: the
  same night, 25 more fresh starts of it and 60 of a short run all came through. The script now prints a failed run.

## Done in 0.18.0

### Why play on after the ending?

Once a player has won five rooms and owns the shelf (the walk `story` needs six runs for the rooms, about fifteen
wins pay for the shelf), most of the puzzles are solved as well. What is
left was more of the same: a step higher in a room that is known, a wave further in an endless run. Nothing asked
for a new decision.

| Candidate | For | Against | |
| --- | --- | --- | --- |
| The long night: five rooms, one suitcase, night after night harder | a new question (what do I take along?), uses every room, toy and sticker that was earned, every night is another route, and there is always a next one | was refused in 0.17.0 as a run of two hours: with six waves a room it is about forty minutes and is saved in between | **built** |
| A puzzle editor with codes to share | puzzles without an end | needs people to share with before the game has any; no server | no |
| Levels of mastery for every toy | a number that grows | a number, not a decision; makes the balance of the ladder meaningless | no |
| A second garden, more rooms | easy to sell | gone after one evening each | no |

Rules and numbers: `docs/gdd.md`, "The long night".

### The rest of 0.18.0

- **Strings without noise** in the music (`docs/music.md`): the largest step between two samples of a room fell from
  about 0.15 to 0.05; in the kitchen to 0.11, which is its wood block.
- **A crowd that can be read**: every toy stands on a dark tile with a pale edge, bricks step back further in a wave,
  bugs have an edge of light, and one that is hidden shines through brighter. Judged in color, in grey and as a
  red-green blind eye sees it.
- **Toys that fill their case**, better lit, with their names until they were built once, and on a phone in two rows
  of seven.
- **Dares are bets**: harder, and who fails loses the coins of the wave (`docs/gdd.md`, "Dares").
- **The finished exe is driven, not only the project** (`docs/testing.md`, "The finished exe"). It found a crash in
  front of the menu that no test and no walk had seen, and a newer save that was called damaged.

### Ten worst things after playing from the first launch to the ending

Walks `story`, `first`, `touch`, `pad`, `modes`, `endgame` and `night`; the pictures were judged one by one.

| | Seen | |
| --- | --- | --- |
| 1 | On a phone on its side the start button hung under the edge with all toys, bricks and luggage in the tray | fixed, with a test |
| 2 | The ending said that one thing is left, a golden window, and the menu sent the player to the shelf: nobody heard of the long night | fixed: the ending, the results and the menu name it |
| 3 | In the first waves five bricks on an empty rug turned almost black, though there was no crowd to step back for | fixed: they step back as far as there are toys |
| 4 | With seven or eight toys "Marble cannon" was written half as large as "Drum" | fixed: short names |
| 5 | The range of a toy was a thick yellow tape that painted the toys in it | fixed: a thin line |
| 6 | In the thickest corner of a late endless run bugs still pass behind three toys in a row | better, open |
| 7 | The same on a phone: a bug is about 12 pixels there | open |
| 8 | Nobody has listened to the music, it was only measured | open |
| 9 | The first win tells ten things on one page | open |
| 10 | Nobody but bots has played a long night | open |

## Done in 0.17.0

### What is new in hour two and hour five

Before 0.17.0 the answer was: another room, another toy, a higher step. New things to have, but the same decision
every wave: where does this brick go, which toy next. What the neighbours do:

- **Emberward** also builds the maze from given pieces. What keeps a run fresh there are finds that change its
  rules and choices between the fights, not only during them.
- **Thronefall** lets the player choose a weapon and perks before a level, and rules that make it harder for a
  better score. The same map is played again as another problem.
- **Bad North** makes every step a bet: this island pays more and may cost a squad.

| Candidate | For | Against | |
| --- | --- | --- | --- |
| Dares: a harder wave for a gift, one per wave | a real choice every wave that depends on the maze that stands; can be left; cheap to read | one more row in the tray | **built** |
| Keepsakes: one thing with a gift and a price per run | another way to play a known room, a goal for hour five (25 stars) | has to be balanced five times | **built** |
| Neighbour effects between toys | much to discover while building | every old result, puzzle and balance number changes; hard to show on a phone; the stickers already do a part of it | no |
| A long night: all five rooms in one run | a great goal | two hours without a break, a phone does not do that | no |
| More toys | easy to sell | fourteen are already hard to tell apart in the tray | no |

Rules and numbers: `docs/gdd.md`, "Dares" and "Keepsakes".

### The rest of 0.17.0

- **Music of our own** for the menu, five rooms, victory, defeat and the ending, in layers that grow with the
  wave (`docs/music.md`). Nobody has listened to it yet, it was measured.
- **A calm tray**: toys are a picture and a price, names stand on the card of a toy (few toys keep them); a wave
  shows only who is left.
- **The toy shelf is a shelf**, with every toy, brick and sheet on it in 3D. The credits roll over the house.
- **Rugs with a pattern, wear, cup rings and a worn way**; the pattern steps back while a wave runs.
- **Toys with silhouettes of their own**: every toy has its own board (round, square, six or eight sides) and
  its own height and width.
- The room select screen keeps the pictures of the rooms above the ladder and the keepsakes.

### Ten worst things after playing from the first launch to the ending

Played with mouse, keyboard, gamepad and touch by the walks `first`, `touch`, `pad`, `padwin`, `release`, `modes`,
`endgame` and `story`; the pictures were judged one by one.

| | Seen | |
| --- | --- | --- |
| 1 | The rooms were a strip of 88 pixels on a 16:9 screen as soon as a step of the ladder was open | fixed: the kind of run stands beside the title |
| 2 | On a phone the texts about the bugs stayed on screen, half dimmed, while a wave ran | fixed: who is left, nothing else |
| 3 | "Add toys or start the wave" with no coins for a toy | fixed |
| 4 | After the first brick was undone the first tip still asked for a soldier, who had nothing to stand on | fixed |
| 5 | The answer of the store lay over the title of the page about the full game | fixed: it stands over the button |
| 6 | Late endless runs fill one corner with toys, there they are hard to tell apart | open |
| 7 | Fourteen toys on a phone are small pictures, the name needs a tap | open |
| 8 | Nobody has listened to the music, it was only measured | open |
| 9 | The hedge behind the garden is a flat dark band on a wide screen | open |
| 10 | A dare was explained by its row only | fixed: the first one gets a word |

## Done in 0.16.0

The seventh round: one look for the whole game, "Night in the room". A real room after dark with one warm
lamp and the moon, worn bricks, old toys, insects like insects, a thin sober interface. The bright look is
gone from the code. Rules, saves, stars and names count as before.

Played at 1920x1080 in one sitting on one save (`tools\autoplay.cmd 1920x1080 story`): from the first
launch through all five rooms to the ending, then endless to wave 28. The ten worst things were:

1. The ending had black blocks behind the trees, flat yellow windows and grass in straight rows. **Fixed**.
2. The hedge of the garden was a wall of black balls. **Fixed**: leaves.
3. A bug that was cold turned bright blue, a new animal in every late wave. **Fixed**: hoarfrost.
4. A beaten boss hung on the summary crossed out in red ink. **Fixed**: it is pinned like in a collection.
5. A beaten boss threw paper over half the rug in the middle of a fight. **Fixed**: half of it, darker.
6. The moon of the kitchen stood behind the letters of the title. Fixed on the way.
7. The cards of the bosses said the name twice. Fixed on the way.
8. In late endless waves the best corner is so full of toys that single toys are hard to tell apart.
9. In a room without many toys a third of the side tray is empty.
10. The rooms in the menu and on the cards of the rooms are fixed scenes, they do not show the player's maze.

- Rooms: each has its own lamp, moon and furniture (`RoomLight`, `RoomAir`), the rug is the brightest place.
- Bricks: colours far apart in brightness, and a sign on the studs of each colour for colour-blind players.
- Interface: Overpass with all Slovak letters (OFL, in the credits), `PageHead`, thin frames, no presents.
- First use of an effect held the picture for up to 28 ms while its shader was compiled. `FirstDraw`
  draws every hidden material once as a speck while the room opens.
- Kitchen wave 17 is easier on steps 0 to 2, where it stopped players with few toys.
- Endless: at most 1.7 times the bugs, the rest of the growth is health; a finished toy can be wound up
  tighter for coins, up to ten times.
- Sounds of the fight are left out instead of cut off when every player is busy (the crackle of late fights).
- The hands of the flicks have a word under them.

## Done in 0.15.0

The sixth round, for the first ten minutes. The look is under review and was left alone: this round
changed what happens, what the pages say and how fast it runs. Old saves, stars and unlocks count as before.

Played at 1920x1080 in one sitting on one save (`tools\autoplay.cmd 1920x1080 story`): from the first
launch through all five rooms to the ending, then endless to wave 28. The ten worst things were:

1. The first waves were six ants on an empty rug and nothing to do. **Fixed**: full first waves,
   luggage, flicks.
2. A late heap was forty legs in one cell and no number. **Fixed**: a heap is one bug with its number.
3. The puzzle page was a wall of locks. **Fixed**: the next box lies open, a wrapped one says why.
4. With seven to twelve toys the niches shrank to slivers when bricks were on offer and stayed so for
   the whole wave, and with luggage and a sticker the start button hung over the edge. **Fixed**: the note
   of the wave asks for what its list needs, the niches keep the rest.
5. On a phone on its side the toys had no names, and from ten toys on the start button was off the
   screen. **Fixed**: names, and never more than three rows.
6. Two buttons for one speed. Fixed on the way.
7. The tip about the flick came back in every wave until it was used. Fixed on the way: three waves.
8. The kitchen is a wall for a player with few toys: the careful bot lost four runs in a row there, all
   to the fruit flies of wave 17, and won with the full parcel. Not changed.
9. From wave 20 on the coins of an endless run pile up (1800 of them) and there is nothing to buy.
10. The late fight still sounds like one long crackle.

- Bots, won of 64, `mazer / focus`: bedroom 97 / 81 before and 95 / 92 now, kitchen 92 / 84 and
  98 / 86, bathroom 98 / 95 and 97 / 89, attic 94 / 83 and 98 / 78, garden 89 / 75 and 95 / 78. A
  beginner with the starting toys: 34 to 50% in the bedroom, 11 to 22% in the kitchen. The ladder from
  step 3 on and the endless run give the same numbers as before.
- Speed: see `docs/testing.md`.

Against Emberward, Kingdom Rush and Bad North: Kingdom Rush lets the player act in every fight (rain of
fire, reinforcements), Brickfort had nothing like it until the flick. Bad North shows a squad as one
readable block, the numbered heap does the same job here. Emberward still has the better answer to
piles of coins: something to spend them on in every wave.

## Done in 0.14.0

The fifth visual round, for a PC with a mouse. No rule, number, puzzle or save changed.

Played at 1920x1080 from the first start through all five rooms to the ending, then endless, and
filmed at 1x and 3x. The ten worst things were:

1. Beside the rug the fourteen toys were pictures and prices without a name. **Fixed.**
2. The note of the wave beside the rug had pictures and counts, no trait and no help. **Fixed.**
3. In the busiest corner toys, bricks and shots hid the bugs, and no door said how many come. **Fixed.**
4. Too much moved that did not have to: marching chevrons, belts between waves, toys that duck, feet
   that jump with every shot, rings that beat, bugs that flash white, a stop of time after every wave,
   half the shop lighting up at once. **Fixed.**
5. The trays of the puzzle boxes were bare, and the cards of the menus looked alike. **Fixed.**
6. In the first hour the toys shrank to thumbnails as soon as bricks were on offer, with half the tray
   empty. Fixed on the way.
7. In the last waves thirty toys, their shots and the paper scraps are still one loud pile.
8. The first waves are slow: six ants walk over an empty rug and the player has nothing to do.
9. The page of the puzzle boxes is a wall of locks for a new player.
10. A late fight sounds like one long crackle, a champion or a leak hardly stands out of it.

- Side tray: every niche has a paper label with the name on two lines, in letters of one size, and the
  price in its corner. The note is a list: picture, name, count, trait and the toys that help. During a
  wave the speed is a wide button where the start button was.
- Bugs: what hides behind a toy or a brick shines through as a flat sticker. Every door shows how many
  bugs still come. Bugs in a crowd carry no health bars.
- Calm: see "Nothing large pumps" in `docs/gdd.md`; `calm_view_test.gd` guards it, `filmlong` films it.
- Menus: every tile, room and challenge has its own color, the boxes of a room their own lid.

Against Emberward, Kingdom Rush and Bad North: Kingdom Rush keeps one plain road under its enemies and
Bad North an almost empty island, so a glance is enough there. Emberward burns brighter than this game
in its last waves and leaves the player to find out what helps. Brickfort now explains more than all
three and is still the one with the most color on the ground.

## Done in 0.13.0

The fourth visual round: clarity on a phone. No rule, number, puzzle or save changed.

Played as a buyer from the first start to the ending and an endless run, and as a beginner, the ten
worst things were:

1. With all fourteen toys the shop was pictures and prices, nobody knew what a coin buys. **Fixed.**
2. Long-legs were a black tangle, woodlice a ribbon, a late kitchen corner a clump. **Fixed.**
3. A lost room on a phone was too dark to read, with bare floor below it. **Fixed.**
4. The note of the wave was mostly blank paper in portrait. **Fixed.**
5. After a lost room the big button led to a puzzle box, not to another try. **Fixed.**
6. Tiles of the shop were narrower than 44 px on a phone in landscape. Fixed on the way.
7. In a late fight toys and shots still lie over the bugs on the busiest corner.
8. In landscape the note of the next wave is still pictures and counts only.
9. The tray of a puzzle box is mostly bare wood while its wave runs.
10. The cards of the menus still look alike.

- Shop: names under the toys on tall phones. Everywhere the first tap, the pointer or the focus of
  a pad opens a card with the name, the price, what the toy does, its numbers and the next step.
- Crowds: long-legs have a pale body and steep legs, a woodlouse is one dome. Bugs that would stand
  in each other are drawn beside each other; the places in the sim are the same.
- A loss: moonlight instead of black. The way of the bug that got in glows, the ribbon shows the bug
  and the rug slides into the room the tray left.
- The wave note in portrait says what is special about each bug and which toys of the player help.
- Speed: the sim walks and hits its bugs with fewer reads, with the same result to the last bit.

The worst thing of all is not in this list, the owner found it: the screen shake, gone since 0.12.1.
Still pictures do not show it, so a heavy wave is filmed from now on (`film` in `docs/testing.md`).

Against Emberward, Kingdom Rush and Bad North: their towers are told apart by outline alone and
their enemies walk on calm ground. Here the bricks are as loud as the bugs, which is the look of
the game but costs clarity in the last waves.

## Done in 0.12.1

The owner played it and the screen shook far too much. Every impact of every toy added to the shake,
so with many toys it never stopped.

- The screen shake is gone, with its setting. So are the zoom at the drums of a boss, at its fall, at
  the last bug and at a cleared boss wave. The camera stands still from the first wave to the last,
  a test guards it (`test_the_camera_never_moves_during_a_wave`).
- Time slows only for the fall of a boss and the last bug of a wave.
- The light of a boss comes and goes slowly. The wagon rocks instead of rattling, resting toys breathe
  and turn less, the coins of the tray no longer jump with every pop.

## Done in 0.12.0

The third visual round, portrait first. No rule, number, puzzle or save changed.

Played as a buyer from the first start to the ending and an endless run, the ten worst things were:

1. Silverfish and earwigs were one ribbon, the kitchen fight a clump. **Fixed.**
2. On a phone the room was a thin slice above the rug. **Fixed.**
3. The tray was a cream block with fourteen cream tiles, blank in wave 1. **Fixed.**
4. Winning and losing ended in a page of text over a dark blur. **Fixed.**
5. A lost run hardly looked different from a running one, least of all in the attic. **Fixed.**
6. The sun on the green rug was acid yellow-green. **Fixed.**
7. The cards of the HUD covered the windows. **Fixed**, two small buttons are left.
8. A boss told its trait twice at once, and after a win the big button led to a puzzle box
   instead of the next room. **Fixed.**
9. In a late fight toys, shots and paper scraps still lie over the bugs on the busiest corner.
10. The cards of the menus all look alike, and the tagline was hard to read on the pillow (the
    tagline is fixed).

- Portrait: a lower camera with a wider lens and a tray that is only as high as it must be. The bed,
  the oven, the tub, the round window and the hedge stand whole above the rug. Tiles keep their size.
- The tray is made of the wood or paint of its room, with niches for the toys, a slate for the news
  and paper notes for the bugs. The numbers of the run stand on its upper board.
- Crowds: one solid shape per bug without plates and feelers, two files, light and dark in turns.
- A loss: night falls over the room, only the toy box keeps a pool of light.
- The results show the boss that was popped or the bug that got in, and the toy of the run.

## Done in 0.11.0

The second visual round, for the view of a run. No rule, number, puzzle or save changed.

- A lost tap: Windows reports a resting mouse pointer again and again, and a button took that for
  the finger leaving it. `TouchGuard` drops these reports while a finger is down.
- Landscape shows the room: a wider lens, a lower camera, the wall with its window, the bed, the
  counter, the bathroom sink, the fence. The stats and the speed are two cards in the corners.
  Rich colors in the rugs again, warm patches and shafts of sun, a real round window in the attic.
- Crowds: bugs in a crowd are smaller, walk in three files and differ in brightness; silverfish and
  earwigs have gaps between their parts and pale heads; toys and the first bug win every overlap;
  toys side by side leave each other room.
- Moments: a boss dims the room, the camera leans in and a ribbon tells its name; its end, the last
  bug of a wave, a win (the toys jump) and a loss (they fall over) are shown before the next page.
  The end of a run can be skipped with any press. With reduced motion the camera stays still and
  the results come at once.
- The tray beside the rug shows a portrait of the next bug with its trait, and it always fits.
- A pad and the keys can read bugs and stickers. The `padwin` walk wins a whole run at 1280x800.

## Done in 0.10.0

A visual round. No rule, number, puzzle or save changed. Compared at the same moments
(`gallery`) in four sizes.

- Fights: calm floor, bricks of one piece without seams, toys on white feet, thin outlines. Health
  bars only after a hit on a hurt bug. Every toy has a shape and a color of shot. The way of the
  bugs gets redder toward the toy box and the box sounds the alarm with a ring.
- Materials: plastic, tin, wood, cloth and lamps shine differently; contact shadows, sun patches.
- Rooms: walls as big as a house, windows with a sky, curtains, shelves, a hedge and a house in the
  garden, each room at its own time of day. The menu looks across the rug at them.
- Motion: toys breathe, look around and are squeezed by a shot; bricks fall, squash and snap;
  pops leave a squashed body for a moment; bosses drop in and swell before they burst.
- Menus: every page has a brick for a head, headings and its own color; panels pop in. The shop has
  bigger pictures and names; what is too expensive is gray, not red.
- Setting "Glow and soft focus" for weak machines, off on phones at first.

## Done in 0.9.7

An input audit, one kind of hand at a time, with two new walks (`touch` and `pad`,
`tools/playtest_hands.gd`), and the whole game in Slovak.

Fingers only (540x960 and 540x1200):

- The finger covered the lower half of a long brick. A dragged brick now floats whole above the
  finger, a ghost that is picked up where it lies does not jump, a tap elsewhere moves it.
- A tap that rolled a little moved the ghost and turned it. Under `TAP_PIXELS` it only turns.
- A brick dragged past the edge of the rug froze; it now slides along the edge.
- Sell sits next to Close and sold at a loss with one slip: it asks for a second tap then.
- After picking it nobody could read what a sticker does, nor what a coming bug does. A tap on it
  tells in the lane.

A gamepad only (1280x800, labels of the Steam Deck):

- The focus was lost when a wave started and after the pause. It goes to the first control on show.
- The focus ring of the toys in the shop was cut off (only four blue corners were left), and a
  toy in hand was a gray square. The ring is whole and the toy in hand is golden.
- Tips that said "tap" name the buttons of the pad. The hints say "D-Pad Move" and "Place" instead
  of Left, Right and Select, and name the speed button.
- A hint of a puzzle box stayed in the lane during the wave.

Slovak: clumsy sentences and wrong cases rewritten, the wave bar and the title of a toy shortened
to one line, long names of puzzle boxes get a smaller font before they lose letters.

Found on the way: from four stickers on the bugs of the wave shrank to 58 pixels in the portrait
tray although half of it was empty (they fill it again), and the "+5" behind the row of stars on
the results was white on cream.

## Known weak points (most important first)

1. **Nobody has played a whole run by hand.** The scripted playtest drives the first bricks
   and toys with real input events and then lets the bot build. The feel of dragging on a
   touch screen, the difficulty for a person and the difficulty order of the puzzle boxes are
   unproven; all balance numbers come from bots.
   The long night is measured with bots only: which four toys a person packs, and whether that is fun, is unknown.
2. Nobody has judged the sounds by ear on a phone speaker, and nobody has listened to the music at all. Tests check peak, silence at the end
   and that all of them differ; `--sfx-probe` measures the mix of a busy fight.
3. The garden asks for planning that the bots do only roughly: a person may find it much easier
   or much harder than the numbers say.
4. No real phone was measured, only an emulator (debug build).
5. Dated boards on Steam are tested with a fake only (app id 480 is never written to).
6. The `touch` and `pad` walks and the driven exe get the events of a finger and a pad, but no real gamepad or
   Steam Deck was held: the pad labels follow the name the driver reports, tested with names only.
7. The marble cannon is still a weak favourite for the bots (`docs/testing.md`). The top as a
   favourite still costs the spreading bot some bedroom wins (53% against about 70%). All
   stickers are within about 14 points of each other, the noise of the study.
8. The credits name the studio as "Adruvo" and the art as made in code; the owner should
   check the wording before the store pages go up.

## Also open

- Real purchase test on Google Play, StoreKit for iOS, a run on real phones (`docs/mobile.md`).
- The 45 achievements and the five endless boards have to be created in Steamworks once the
  app exists (`docs/release.md`); run `tools\steam_check.cmd` then.

## Needs the owner

Store accounts, app ids, prices, store pages, the wishlist link (the demo button shows a
note until `GameConfig.FULL_GAME_APP_ID` or `GameConfig.STORE_URL` is set), real purchases on a test account. See
`docs/release.md`.
