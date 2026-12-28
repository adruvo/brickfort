# Brickfort: game design

## One line

On the floor of a toy room you snap toy bricks into a maze while bugs march toward the toy
box, and the toys you stand on the bricks shoot.

## Pillars

1. **The maze is yours.** There are no fixed tower spots. Every brick changes where the
   bugs walk, and the game shows the new path before you commit.
2. **Clear at a glance.** One screen, one rug, bright toys on bright bricks, dark bugs.
   A wave is readable on a phone held in one hand.
3. **A toy room, not a war.** Tin soldiers, a water pistol, paper planes. Bugs pop, nobody
   dies. Sounds are clicks, plinks and old toys, the music is a worn
   music box in a room after dark (`docs/music.md`).
4. **Fair money.** Free to try on phones, one purchase unlocks the rest. No ads, no timers,
   nothing random for money.

References: Emberward for the genre (tetromino maze pieces between waves), Kingdom Rush
for clarity, Toy Story for the room. Names, art, toys and numbers are our own.

## Platforms and price

| | Phones | Steam |
| --- | --- | --- |
| Orientation | portrait, one thumb | landscape, also Steam Deck |
| Model | free to try, one unlock for everything | 14.99 USD, a demo with the free content |
| Input | touch | mouse, keyboard, gamepad |

Both come from one build and one layout system. Free and demo players get the whole
bedroom with difficulty steps 0 to 2, the daily run, the first 3 puzzle boxes, the tin soldier, the water pistol, the marble cannon
with both branches each, the robot as a gift after a run, the three promises of the bedroom and, through the toy shelf, coin studs,
carpet studs and sticker sheet A. The full game adds the kitchen, the bathroom, the attic and the garden, steps 3 to 10, the
endless and the weekly run, the other puzzle boxes, the
paper planes, the spinning top, the drum, the surprise box, the modelling clay, the magnifying
glass, the toy train, the paint pot, the nesting doll, the hungry frog, fancy brick shapes and
sticker sheets B to E. A run of the full game that was saved cannot be continued without it.

## Scope of 1.0

The target for the first paid release. All designs, names and art are our own.

| | 1.0 | now |
| --- | --- | --- |
| Rooms with an own rule and an own boss | 5 | 5 |
| Toys with two exclusive branches | 14 | 14 |
| Kinds of bugs (without dustlings and butterflies) | 19 | 19 |
| Stickers | 30 | 30 |
| Difficulty steps per room | 10 | 10 |
| Puzzle boxes (fixed bricks and toys) | 40 | 40 |
| Modes | run, endless, daily, weekly, puzzles | all five |
| Achievements | about 40 | 45 |

Not planned for 1.0: online co-op, a story campaign, Steam Workshop.

## The run

One room is one run: 20 waves, 10 to 22 minutes of waves at 1x speed (`test/balance` holds every single won run to that). The speed (1x, 2x, 3x) is one wide
button where the start button was before the wave, also key F and gamepad Y. There is never more
than one. On an upright phone a small one over the room shows it while building, too.

```
build phase                               wave
  pick 1 of 3 brick pieces (or skip +12)    bugs walk the shortest path
  place it: ghost, path preview, confirm    toys shoot, bugs drop coins
  lift a brick that lies (from wave 4)      a woodworm gnaws at the wall
  buy, upgrade, sell toys                   a bug in the toy box costs lives
  after waves 2, 5, 8, 11, 14, 17:          toys can still be bought and upgraded
                                            a flick throws one bug back
    pick 1 of 3 stickers                  wave cleared: bonus coins, next build phase
  press Start wave
```

- The rug is 11 x 15 cells. Bugs enter at the top and, later in the run, also through a
  second hole. The toy box is at the bottom, in the attic in the middle, in the garden on a
  wagon that rolls on.
- The first build phase gives 2 bricks, every later one gives 1. A piece that would wall
  the toy box off is refused: the ghost turns red and the tray says why.
- From wave 4 on a brick that lies can be picked up with its toys and laid somewhere else, once in every
  build phase for nothing (three times when the room moved), then for 25, 50, 75 coins. The whole design of the moving maze is in
  `docs/moving-maze.md`.
- The last brick, new or lifted, can be taken back (Undo) until the next one is placed, a toy stands on it or
  the wave starts. The same three pieces come back, so undo is not a reroll.
- **Nobody waits long in a wave** (`TdCall`, the button beside the speed). While others still wait behind the
  door they can all be called in at once; when only a few are left and far away the next wave comes now and they
  return, healthy, as its first bugs; else everybody can be driven on, 35% faster each time, at most three times and nine seconds apart. A call pays 1 to
  12 coins. In no wave pass more than 12 seconds without a bug that falls or something to call; the fights with a
  boss ask for a flick instead ([bosses.md](bosses.md)). The setting "Waves start by themselves" (off at first) starts the next wave six seconds after
  the last choice, and any press gives the time back.
- A golden pennant in the shop marks the toy the floor lacks for the heaviest group of the next wave
  (`TdCounsel`). It hangs only while no toy on the floor answers that group.
- The tray shows which bugs come next and how many. A bug met for the first time is
  introduced with one sentence about how to fight it.
- News, tips, refusals and the health of a boss share one lane on top of the tray, so nothing
  ever covers the rug (`TrayBoard`). A message stays as long as it takes to read, about five words a second
  (`Letters.reading`). The length of the bugs' way stands on the tray next
  to three arrows, and shows the change while a brick is held: it is what a maze is about.
- The tray is read in one look: the next wave, the toys as pictures with their price, the button. While a
  wave runs only the bugs that are left are shown. The words are on the card of a toy or a bug.
- The shop shows only toys the player has. Few toys get big tiles, up to 14 still fit. A toy
  the coins do not reach has a pale tile and a red price, its picture stays readable.
- Bricks are placed only between waves. The path shifts under walking bugs only when somebody breaks it: a
  woodworm, or the dung beetle that kicks the wagon.
- 190 coins and 20 lives at the start. Win by clearing wave 20, lose at 0 lives.
- The run is saved after every build action. Killing the app in the middle of a wave
  returns to the build phase before it.

## Bricks

Base shapes: I4, O, L, J, T, S, Z, I3, corner. Fancy shapes (full game): plus, U.
About a third of the offered pieces carry one special stud:

| Stud | Effect | Unlock |
| --- | --- | --- |
| Boost pad | the toy standing on it deals 35% more damage | from the start |
| Coin stud | pays 6 coins after every wave | toy shelf, 3 stars |
| Fluffy carpet | bugs on the cells next to it walk 30% slower | toy shelf, 8 stars |

## Rooms

| | Bedroom | Kitchen |
| --- | --- | --- |
| Opens | from the start | full game, after 10 cleared waves in the bedroom |
| Floor | a worn rug on boards, the bed | a checked cloth on stone tiles, cupboards, the stove |
| Mazing rule | the beach ball: after waves 6, 11 and 15 it rolls onto four cells, pushes out what lies there and stays until it rolls on | conveyor belts. No brick fits on a belt. A bug walking with it is 1.8 times as fast, against it half as fast. The belts turn around after waves 4, 8, 12 and 16 |
| Own bugs | spider, dust bunny, wasp | roach, fruit fly, snail |
| Boss | the ant queen: stops and lays ants | the roach king: his stomp knocks toys over for 3 seconds |

The kitchen has three belt layouts; the seed of the run picks one. The path preview counts
belts, so the number next to the arrows is always the walk in steps of open floor. The good maze
leads the bugs against a belt, and turns into a bad one when the belts turn: the player has
to build for both directions.

| | Bathroom | Attic |
| --- | --- | --- |
| Opens | full game, after 10 cleared waves in the kitchen | full game, after 10 cleared waves in the bathroom |
| Floor | a bath mat on worn tiles, the tub, a razor and a brush | a patched quilt on dark boards, trunks, covered furniture, an open hatch |
| Mazing rule | a pipe with two ends. A bug that steps on one end comes out at the other, so the pipe is a shortcut right through the maze. No brick fits on an end. One of three floors per run. After waves 5, 11 and 15 the plug wanders and the far end opens somewhere else | the toy box stands in the middle. After waves 9 and 15 one hole closes and a trapdoor opens at another edge. The second hole is at the bottom, so bugs come from both sides and the way has to wind around the box like a snail shell |
| Own bugs | silverfish, woodlouse | firefly, long-legs |
| Boss | the centipede: six tail pieces follow it, and while one is left the head feels only 30% of the damage | the stag beetle: lowers its horns and charges; whoever holds it ends the charge |

The way into the pipe counts as one step, so the number next to the arrows always tells whether the
pipe is a shortcut or not. The good maze makes its ends lie badly: one of them behind a
wall, or at the far end of a lane the bugs have to walk anyway.

### The garden, the finale

| | Garden |
| --- | --- |
| Opens | full game, after 10 cleared waves in the attic |
| Floor | a sandpit on the lawn, a fence, a flower bed, a watering can |
| Mazing rule | the toy box stands on a wagon. After waves 3, 6, 9, 12, 15 and 18 it rolls on to the next of three known places and later comes back to the first one. The bricks stay. One of three floors per run |
| Own bugs | earwig: it knows where the wagon goes next, walks there and lies in wait, so two ways are in use at once. Caterpillar: where it pops a butterfly comes out and flies straight to the toy box |
| Boss | the dung beetle: at 70% and at 40% of its health it kicks the wagon, which rolls to its next place in the middle of the wave. Whoever stands where it arrives is sent back three cells |

In the other rooms the player makes one way longer and longer. Here a maze that is perfect for
one place of the box is a short cut three waves later. What works is a long trunk near the
holes, which every way has to use, with the toys along it, and short branches to the three
places. Nothing about it is a surprise: a ghost of the wagon and orange arrows show the next
place and the way there all the time, the tray shows both lengths ("38 (31)"), and the
number of the second one changes while a brick is held. A brick that would cut off any of the
three places is refused.

**The ending.** The first win in the garden is the end of the story: evening, the house from
outside, the five windows of the rooms light up one after the other, the wagon with the toys
rolls home, three short lines (`HouseScreen`, skippable at any moment). The last line is the
reason to go on: winning step 5 of the ladder or keeping the three promises of a room turns its window golden. Every new
golden window shows the house again, with five of them a golden star stands at the toy box in
every room from then on, and the menu card names the next window (`NextStep`).

The room select screen shows all rooms with a live picture, the best wave or the wins and
the difficulty steps. The very first run skips it. Before the first win in a room there is
only the rooms and the button: the ladder and the endless run appear when they open.

### The cellar and what else waits after the ending

A sixth place with water that rises and falls, four bugs, two guests and a second boss for every old room:
[second-half.md](second-half.md). The menu, the shop page and the first five rooms never mention them before.

Beside them the house gets whims: a biscuit every bug fetches first, toys that quarrel side by side, moonlight that keeps toys awake on
dark bricks only, a scent where the last bugs fell. Each makes the usual floor wrong, a new one in the middle of a run:
[late-game.md](late-game.md).

## The first hour

The first runs have to teach, be lost late or won narrowly, and every lost one has to bring
the next one closer. Nothing of this is hidden:

- **A gentle and a full start.** On the steps 0 to 2 the bugs of the first nine waves have less
  health (40% of it in wave 1, all of it from wave 10 on), on the steps above 65%. In return the
  first waves (`WaveTable`: seven in the bedroom, five in the other rooms) have more bugs that
  come faster: a crowd to shoot at from the first toy on, not six ants in a row.
  Wave 17 of the kitchen is eased there as well: 26 fruit flies in two groups instead of 36 in one.
- **Something to decide in every wave.** Three things a new player can do before there are
  coins for many toys:
  - *Luggage* (`LuggageCatalog`, waves 1 to 10, steps 0 to 2). A few bugs carry something, and it
    does something where they pop: a biscuit pays 6 coins, a firecracker hurts everybody around it,
    a jam jar leaves a sticky puddle, a music box makes all bugs dance on the spot for 2.4 s, a
    spare brick is one more to place, and a balloon carries its bug over the maze until the first hit
    bursts it. The wave note shows the luggage before the wave starts, always the same in a room, so
    the question is where to catch the carriers.
  - *Flicks* (`TdFlick`). Three times in a wave the player throws one bug 2.6 cells back along its
    way with a click, a tap or the rug cursor, and one comes back every 7 seconds. It bruises: an ant
    of the first waves pops, a balloon always bursts. Which bug is worth one?
  - *Tags* (`ToyTags`). After a wave every toy shows for a few seconds how many bugs it popped, the
    best one in gold: the next coin has an address.
- **Why it was lost.** The results of a lost run name the bugs that got through and the one
  thing worth trying next: shooters for flyers, robots for armor, a longer way, spare coins,
  upgrades (`RunReview`).
- **The parcel.** Every lost run puts one gift into the parcel for the next run in that
  room: 2 bricks, 60 coins, a sticker, 5 lives. The results and the room select screen list
  them, a button leaves the parcel closed, the first win ends it (`HelpParcel`). Step 0 only.
  For the attic and the cellar two gifts are packed before the first try.
- **A toy after every run** that cleared five waves, one of two (`ToyGifts`, [road.md](road.md)).
- **What is next.** The results show how many stars are missing to the next unlock.

Over 48 simulated careers of a new player (starting toys, stars spent between runs) 42% win their
first run (23% in 0.14.0), the median first win comes in run 2 and eight of ten have won by run 4.
`tools\career.cmd` measures it.

The bugs that are left 80 seconds after the last one came out lose their patience: they walk 1% faster with every
second, up to two and a half times as fast, and the game says so once. Before 0.25.0 a boss could be held for ten
minutes.

## Difficulty ladder

Ten steps per room. Every step adds one rule and keeps the rules below it. Winning a step
opens the next one in every room that was won before, a win pays 2 extra stars per step.

| Step | Rule | Health of the bugs |
| --- | --- | --- |
| 1 | every choice is between two special cards, never a plain crowd | +8% |
| 2 | 12 lives instead of 20 | +8% |
| 3 | both holes are open from wave 3 | +18% |
| 4 | cleared waves pay 30% fewer coins | +18% |
| 5 | every 10th bug is a golden champion with 3 times the health (and twice the coins) | +22% |
| 6 | only the harder one of two cards still has a gift | +30% |
| 7 | two bricks and two stickers to choose from instead of three, no sticker after wave 17 | +38% |
| 8 | the boss already visits in wave 10, with 20 to 50% of its health | +38% |
| 9 | a second guest comes, in wave 16 | +48% |
| 10 | two bosses come in wave 20, the second with 30 to 90% of the health | +48% |

The rules alone do not bite equally hard. The health column evens the steps out. The bedroom,
the kitchen and the garden take about the number in the table, the attic a fifth of it and
the bathroom a quarter (`LadderCatalog.ROOM_SHARE`), because the rules hurt more where a
pipe shortens every maze. The room select screen names the number of the chosen room, so
nothing is hidden.

The rooms are ordered for a good player: the bedroom and the kitchen are the easiest, then
comes the bathroom, then the attic and the garden. The last step is for experts in every
room: the better of the two careful bots wins 6 to 8 of 100 runs there (`docs/testing.md`).

## Endless run

Opens with the third win, in every room that was won. It does not repeat the twenty known waves: the run starts
with 420 coins, 6 bricks and a sticker, every wave climbs like 1.6 normal ones, a sticker
comes after every second wave, the boss in wave 10 and then every 5 waves, with a second one
from wave 20. From wave 10 on the late waves return in a new order with 9% more bugs and 2% more
pace per wave. No wave gets more than 1.7 times the bugs it is made of: from wave 18 on the rest comes
as health, so a late wave is hard and not only a heap. Health follows the curve of the normal run without an end, and after wave 10 the bugs
get used to being slowed, held, pushed and punched (4% per wave), so no trick holds forever.
The careful bots clear 11 to 15 waves on average, in 10 to 25 minutes; the best run got to wave 26.

**Few toys, strong ones** (`EndlessTable`, `TdJoin`). A rug with thirty toys has no decisions left and
nobody can read it. So an endless run holds twelve toys, and what is worth a place is the question:

- *Joining.* A finished toy takes in another finished one of its kind. The other one leaves the rug, its brick
  stays and is free for something else. The toy that stays deals 80% more, reaches a fifth of a cell farther,
  keeps the higher number of turns and the age of the older one, and it looks it: larger, on a brass plate with a rivet
  for every toy inside. Three can go in. It costs nothing, but one strong toy covers one place where two covered two.
- *Winding.* A finished toy can be wound tighter: 10% stronger per turn, ten turns, 150 coins for the first
  and 75 more for each one after it.
- A drum helps others: it has nothing to wind and joins nobody.
- A run saved before the limit keeps all of its toys; it gets no new ones until it is under twelve.

The eight best runs per room are kept in the save and shown in the room select screen and in
the results; the score also goes to the board `endless_<room>`. An endless run pays a star
per wave and opens nothing on the ladder. Its results name what to aim for: the best wave
of the room to beat, the next endless achievement with how far it is, and a toy the run did
without (or the one that dealt least) with a sticker it did not take.

## Puzzle boxes

Forty handmade boxes: a floor with glued bricks, a few loose bricks, a few toys and one
wave. Everything has to be placed well, nothing can be bought, one bug in the toy box loses.
A failed try puts everything back as it was built, at once. Boxes open in order, two at a
time, so one hard box never blocks the way. A solved box pays a star, one solved without a
hint pays two. Hints come in steps: first the idea, then one spot after the other.

The page is a path, not a wall of locks. The box that is next lies open on the left (`PuzzleCard`):
its floor, what it is about, which bugs come, what is in it and what it pays, and one button plays it.
The boxes stand in rows by room. One that is still locked can be looked at as well: its card says
which boxes to solve first.

| # | Box | Idea |
| --- | --- | --- |
| 1 | The long way | close the gap the bugs use |
| 2 | Three doors | defend one wall, not three |
| 3 | Hairpin | a top between two lanes hits both |
| 4 | Boost pad | the pad decides where the toy stands |
| 5 | Carpet | slow them where the toys can see them |
| 6 | Light beam | lead the bugs along the beam |
| 7 | Air mail | flyers ignore the maze |
| 8 | Snail shell | the surprise box throws the snails past the other toys once more |
| 9 | Treadmill | against the belt is twice as long |
| 10 | Drum circle | support in the middle |
| 11 | Two holes | join two ways before the toys |
| 12 | Dust storm | hold a crowd together for the blast |
| 13 | Turn back | the right toy for the right bug |
| 14 | Fly swarm | guard the end of the flight line |
| 15 | Tea party | everything at once, with the ant queen |
| 16 | Pipe dream | wall in the mouth of the pipe |
| 17 | Slippery guests | silverfish feel no slow: let them pass the top twice |
| 18 | Roly-poly | one hard hit instead of many, or hit again later |
| 19 | Sticky floor | clay holds the crowd where the marbles land |
| 20 | Round the box | wind the way around the box in the middle |
| 21 | On stilts | long-legs walk a straight line, the ants do not |
| 22 | Hot light | keep the same beetle in the light |
| 23 | Last stop | one train, two ways: put it where they meet |
| 24 | The long tail | first the tail, then the head |
| 25 | Night in the attic | hold the stag beetle when it charges |
| 26 | Sisters | the little sisters hit two bugs at once: put them between two lanes |
| 27 | Dinner time | the frog under the flight line, the marksman along a lane |
| 28 | Undercoat | paint first, the robot where the paint is still wet |
| 29 | Thinner | the popgun is useless until the thinner ate the shells |
| 30 | Half a portion | the top bites, the glutton right behind it swallows |
| 31 | Two addresses | earwigs and ants part behind the wall: fight in front of it |
| 32 | The fork | make the ways part as late as possible |
| 33 | Cocoon | pop the caterpillars at the top, the butterflies need a long flight |
| 34 | Butterfly net | clay holds the caterpillars under the line of the frog |
| 35 | Once more, please | throw them back through the paint into the light |
| 36 | Wet rails | paint at the box end, where the train leaves |
| 37 | Short lunch break | the drum makes the frog chew faster |
| 38 | Slow delivery | against the belt, frozen in front of the doll |
| 39 | The kick | the beetle turns around twice: stand where it has to pass each time |
| 40 | Good night, garden | everything once more |

Every box has a stored solution that wins and a naive layout that loses; a test plays both,
and an empty floor loses too. `tools\puzzle_lab.gd` found the solutions and the health of the
bugs: at most 3 of 100 random layouts win (8 in the first three boxes), and at most a third of
the layouts that only look for the longest way (40% in the first box, which teaches it).

## Tonight's cards

What comes in waves 7 to 19 is dealt from cards by the seed, two cards lie on the table before waves 8, 11, 14 and 17,
and a guest comes in wave 10 or 13. The player picks a card first and builds for it then. All rules, cards, guests and
gifts: [cards.md](cards.md). In a room that was never won only one card of the run is a hard one, before wave 14 or
17. They took the place of the dares, which asked for the same thing (a harder wave for a
gift) without changing what the player does.

## Keepsakes

A win in a room gives an old thing out of it, from the second win of a player on. One may be taken along into a normal run; each gives
something and takes something, so a room that is known asks for another way to play (`KeepsakeCatalog`). A win with
a keepsake puts a star on it for that room: twenty-five in all.

| Keepsake | From | Gives | Takes |
| --- | --- | --- | --- |
| skeleton key | bedroom | the gifts of cards are twice as big | 12 coins for every wave without a gift |
| shopping list | kitchen | toys cost 30% less | upgrades cost 35% more |
| tin bucket | bathroom | one more brick after every wave | half of the coins for a cleared wave |
| old photograph | attic | two stickers of an offer instead of one | the run starts with 6 lives |
| glass marble | garden | every toy hits 30% harder | only two toys of a kind |

Daily, weekly and endless runs go without, so their scores stay comparable.

## The road

What a player gets and wants from run to run, the keys and the doors, the promises, the short night and the three goals of
the menu stand in [road.md](road.md) (`Road`, `ToyGifts`, `DeedCatalog`, `TdDeed`, `RoadGoals`).

## The long night

What is there to do after the ending? The ladder, the puzzles and the endless run ask for more of the same room.
The long night asks for something else: **what do you take along?** (`NightCatalog`, `NightPlan`, `NightRun`,
`TdSuitcase`). It opens with the first win in the garden and stands on the challenges page from the first day,
locked, so that everybody sees what waits behind the last room.

- All five rooms in one go, in another order every time, six waves each. The first room starts where a normal run
  is in wave 4, the last one ends with its boss.
- **They remember.** The toy that did the most in a room is known in the next one: some bugs bring a bottle cap, and
  that toy bounces off it. Any other toy knocks it off, and so does the finger. All of it is in [night.md](night.md).
- **The stairs** have two doors and two things: which room comes next, and what goes along (the best brick with its
  toys, a shut door, firecrackers, jam, music boxes, a toy from the shelf).
- After every room the bricks, the coins and the other toys stay behind. **Four toys fit into the suitcase.** They
  keep their upgrades and cost nothing in the next room. The page that asks shows the next room and what bends it,
  so the choice is a plan: a sharpshooter for the long lanes of the attic, or two tops for the flyers of the garden?
- Hearts and stickers go along, three hearts more for every room that was held. Every room begins with a sticker and
  gives one more in its middle, so a night grows into a build of ten stickers that no other mode gives.
- Every night that is held makes the next one harder, without an end: 15% more health per night, and from the second
  night on one room more with a harder rule out of the weekly run.
- The run is saved between the waves and between the rooms; nobody has to play it in one evening.
- It pays four stars per room and ten for the whole night, has three achievements (night 1, 3 and 7) and is the goal
  that the menu offers right after the ending.

`tools\balance.cmd 48 night-N`, whole nights held by the two good bots (`mazer` / `focus`): night 1 75% / 71%,
night 5 21% / 58% (24 nights each, 0.24.0; before the caps 71% / 92% and 19% / 79%: one strong toy no longer carries a
night). The waves alone last 14 to 20 minutes at normal speed; with
building a night takes about forty.

## Weekly run

Beside the daily run: one seed, one room and 2 or 3 rule twists per ISO week, the same for
everybody, with everything unlocked. One twist always helps (bricks, coins, stickers, cheaper
toys, more reach), one or two hurt (a swarm, giants, pace, few lives, less pay, no
water, champions). It can be played as often as you like; the best score counts. The results
go to the board `weekly_<week>`.

## Achievements

43, defined in `AchievementCatalog` from what the save file knows, so an old profile gets
what it already earned. They are shown on their own page with progress and handed to the
platform through `Platform.backend`. None of them needs luck or a certain date.

## Toys

Toys stand on bricks, one per cell. The first upgrade picks one of two branches for good,
the second one makes that branch stronger. Both cards are on the tray at the same time with
one sentence each. Branch A toys wear a yellow band, branch B toys a blue one, and every
branch changes the model. A toy bought in the current build phase sells for its full price
(an undo), later for 60%.

| Toy | Cost | Role | Branch A | Branch B |
| --- | --- | --- | --- | --- |
| Tin soldier | 50 | cheap single shots | Sharpshooter: long range, shoots through a line | Popgun: 3, later 4 bugs per shot |
| Robot | 120 | slow beam through a line, ignores armor | Cross beam: four directions | Shock beam: holds what it hits |
| Water pistol | 70 | slows | Ice water: every 6th jet freezes | Sprinkler: wets everything around |
| Planes | 95 | very long range, flyers first | Squadron: 3, later 4 planes at different bugs | Bomber: one huge blast |
| Marble cannon | 90 | lobbed splash, ground only | Bouncer: hops on to 2, later 4 bugs | Jam marbles: a puddle that slows and hurts |
| Spinning top | 80 | hits everything next to it, flyers at 75% strength, goes through armor; bugs in its whirl wobble at 75% speed | Giant top: much wider | Frenzy: 4% faster with every pop until the wave ends |
| Drum | 90 | support: toys in reach shoot 28% faster | Bass drum: its beat hurts and stuns | Golden cymbals: pops nearby pay extra coins |
| Surprise box | 100 | the lid waits until a bug stands right at the box, then it throws everybody around it 5 cells back the way they came, and they land hard. The same bug flies a quarter less far every time, so no box holds anybody for good. Not even a boss stays on its feet: it stumbles one step. Silverfish and the centipede cannot be thrown. Ground only | Boxing glove: throws them 7 to 9 cells | Confetti: hits harder and leaves them dizzy |
| Modelling clay | 70 | lays up to 3 sticky lumps on the way in reach; whoever steps into one is held for a moment. Ground only | Sticky clay: 4, later 5 lumps that hold longer | Cracker clay: the lumps go off and hurt the group |
| Magnifier | 90 | a steady ray that gets hotter the longer it stays on one bug, up to seven times as hot | Prism: 2, later 3 rays | Burning glass: sets bugs on fire, the fire jumps when one pops |
| Toy train | 115 | leaves the box end of the way in reach and rides against the bugs, 9 steps far, ramming everybody once and pushing them a step back. Ground only | Freight train: hits harder, pushes 2, later 3 steps | Express: leaves more often and rides up to 20 steps |

| Paint pot | 85 | hardly hurts: whoever it splashes takes 30% more from every toy for 4 seconds. It looks for dry bugs | Thinner: 42, later 62% more, and armor and shells do not count | Gold paint: painted bugs pay 1, later 2 coins more |
| Nesting doll | 70 | weak when bought, 8% stronger for every wave it stands, up to 5 waves. Ground only | Big sister: 10, later 12% per wave, for 14 waves | Little sisters: two at once, a sister more after every second wave, up to five |
| Hungry frog | 90 | swallows small flyers whole and everybody who has less than 30% of its health left, then it chews for 2 s. No bosses, no closed shells | Glutton: half, later 65% of the health is enough | Long tongue: reaches 3.2, later 4.2 cells and takes 2, later 3 at once |

Each of the last three plays a part none of the others has: the paint pot makes other toys
better against a target (the drum makes them faster), the doll is worth most when it is bought
early, and the frog finishes what the others started.

**Six toys go along** into a run, chosen in one press before wave 1, and **five pairs of toys do something together**
that neither can do alone: robot and water, paint pot and train, clay and magnifier, top and marble cannon, surprise box
and frog. The pairs are found by playing and noted on the shelf. All rules: [together.md](together.md).

The numbers are in `src/data/toy_catalog.gd`: five columns per toy (bought, A1, A2, B1, B2).

## Bugs

| Bug | Hit points | Speed | Notes |
| --- | --- | --- | --- |
| Ant | 18 | 1.1 | the swarm, walks in lines |
| Spider | 14 | 2.0 | fast |
| Dust bunny | 85 | 0.7 | tanky, splits into 2 dustlings, costs 2 lives |
| Beetle | 70 | 0.8 | armor 5: weak shots barely scratch it, costs 2 lives |
| Wasp | 30 | 1.35 | flies straight over the bricks |
| Ant queen (boss) | 1700 | 0.42 | armor 3, stops every 6 s and lays 2 ants, a flick before spoils it, costs 8 lives |
| Roach | 44 | 0.95 | a hit makes it run 2.3 times as fast for 1.3 s, then it needs a rest |
| Fruit fly | 9 | 1.5 | tiny, flies, comes in swarms of up to 50 |
| Snail | 95 | 0.6 | the shell swallows 8 hits however strong they are: many weak shots first |
| Roach king (boss) | 1750 | 0.45 | armor 4, rears up every 6 s and stamps: toys within 2.3 cells fall over for 3 s, a flick before throws him on his back, costs 8 lives |
| Silverfish | 24 | 1.45 | slippery: nothing slows, holds or pushes it |
| Woodlouse | 72 | 0.75 | armor 2; below 60% health it rolls up for 2.4 s, takes a fifth of the damage and rolls faster, once. Costs 2 lives |
| Centipede (boss) | 1250 and 6 tail pieces with 130 | 0.5 | armor 3; with tail pieces left the head takes 30% of the damage, without the head they run. Flicks tear the pieces off; every 7 s the head rears up and then runs. Costs 8 lives |
| Firefly | 34 | 1.0 | flies and heals everybody around it by 6% of the full health per second |
| Long-legs | 48 | 0.6 | steps over every brick straight to the box, but every toy can hit it |
| Stag beetle (boss) | 1900 | 0.42 | armor 5, aims every 7 s and charges at three times the pace until something holds or flicks it. Costs 8 lives |
| Earwig | 46 | 1.05 | garden. Armor 1. Walks to the next place of the toy box and gets through there |
| Caterpillar | 105 | 0.6 | garden. Costs 2 lives. A butterfly comes out where it pops |
| Butterfly | 30 | 0.9 | flies straight to the toy box |
| Woodworm | 200 | 0.85 | in waves 12, 15 and 18, in the last one two. Stops at the brick that costs it the most steps (8 or more), gnaws 7 s and goes through; a push makes it start anew. The brick comes back to the hand with its toys. Costs 2 lives |
| Dung beetle (boss) | 1800 | 0.45 | armor 4, throws dung at the closest toy every 7 s (silent for 3.5 s), below 70% and 40% health it kicks the wagon instead, costs 8 lives |

Wide bugs (dust bunnies, beetles, snails, woodlice) walk in two lanes and keep their distance in each,
so a slowed crowd forms a queue instead of one lump.

Hit points grow with the wave: `1 + 0.05 s + 0.006 s^2 + 0.0022 s^3 + 0.00012 s^4` with
`s = wave - 1`, times a number per room (`WaveTable.ROOM_HP`, 0.89 to 1.19).
Stuns do not stack: after one a bug cannot be held for twice its length, and bosses only
feel a third of it.

## Stickers

One of three after waves 2, 5, 8, 11, 14 and 17. They last for the run. 45 of them, and
almost all change a rule, so a choice shows on the rug.

- Base (9): gold star (10 coins for every 10th pop), sharp pencil (the first hit on an
  unhurt bug counts double), rubber band (half a cell more reach), wind-up key (double speed
  in the first 8 seconds of a wave), plaster (2 lives now, 1 after every clean wave), spare
  bricks (2 now), and the crayons: toys on red bricks hit 50% harder, on blue ones reach one
  cell farther, on yellow ones shoot 40% faster.
- Sheet A (7): sticky tape (slows last three times as long), piggy bank (10% interest after
  a wave, 40 at most), big marbles (blasts 60% wider), domino (a toy with two neighbours
  hits 25% harder), lone knight (a toy without neighbours hits 60% harder),
  blanket (once per run 5 lives back instead of the end), coupon (upgrades cost 20% less).
- Sheet B (7, full game): bubble gum (every 5th bug is slow for good), glitter (every 6th
  shot hits three times as hard), price tag (the first toy of every build phase costs half),
  wet paint (slowed bugs take 30% more), jam jar (every 3rd pop leaves a puddle), guard dog
  (throws out the first bug that gets through in each wave), twins (a toy next to one of
  its kind shoots 35% faster).
- Sheet C (7, full game): firecracker (every 8th pop explodes), night light (toys within 4
  cells of the toy box shoot 60% faster), fly paper (flyers 15% slower, every toy can hit
  them), can opener (no armor, no shells), moving box (toys sell for the full price),
  treasure map (a coin per step of the shortest path after every wave), party hat (fully
  upgraded toys shoot 25% faster).
- Sheet D (6, full game): ruler (every step of the path over 25 makes all toys 1% stronger,
  40% at most), hourglass (every 15 seconds all bugs stop for a moment), snowball (every pop
  makes all toys 1% stronger until the wave ends, 35% at most: the sticker for crowds), shiny stud (boost pads give 120%
  instead of 35%), ball of wool (held bugs take double), green crayon (toys on green
  bricks slow whatever they hit).
- Sheet E (9, full game): skirting board (toys at the edge of the rug hit 60% harder), rainbow
  (a toy with bricks of four colors around it hits 40% harder), broom (the last six bugs of a
  wave walk at half speed), scraped knee (3% stronger per lost life, 45% at most), slingshot
  (bosses and champions take double, the other big bugs - bunnies, beetles, snails, woodlice,
  caterpillars - 50% more: the sticker for big bugs), album (3% faster per kind of toy on the rug), favourite
  toy (the oldest toy shoots twice as fast), sore feet (bugs on their way for 20 seconds take
  40% more), swap box (a skipped brick pays 45 coins instead of 12).

## Meta: the toy shelf

Every run earns stars: one per two cleared waves, five for a win, up to four for lives kept
and two per difficulty step of a won run. Toys have no price: they come one after the other after a run
([road.md](road.md)). Stars buy the rest: coin studs 3, carpet studs 8, sticker sheet A 14; in the full game also
fancy bricks 20 and the sticker sheets B 32, C 48, D 64 and E 80. A first lost run usually pays for the first of them;
inside a run the first sticker comes after wave 2, about two minutes in.

The shelf is a piece of furniture with every toy, brick and sheet standing on it. What is not owned yet stands in
the dark, with its price when it has one; the chosen thing turns slowly.

## After a run

The results name what is new (the kitchen, the next difficulty step) and open the
statistics: damage, share of all damage, popped bugs and help (bugs slowed or held, shots
hurried) per toy, the strongest first. Sold toys keep their numbers. In a run the tray shows
what the selected toy has dealt so far.

## Daily run

One seed and one room per UTC date (the free version always plays the bedroom). Everyone with
the same edition gets the same rules so scores can be compared: one twist of the weekly run
(`DailyRules`) and, in the full game, a toy box of the day: six of the fourteen toys, always
the tin soldier, at least two that hit flyers and at most one drum. A different box every day
asks for a different maze, so the daily run does not turn into the same build. The free
version plays with its starting toys. The score
(100 per wave, 1 per bug, 500 and 25 per life for a win) goes to the leaderboard through
`Platform.backend`.

## Onboarding

The main menu is one big card and four tiles, not a list. The card always names the next
goal and starts it: the first run, the newest room, a promise, the short night, the long one, the next step, the endless
run, the next box (`NextStep`). Two quiet lines under it name the goal of the evening and of the month (`RoadGoals`). With a saved run the
card continues it. The results screen offers the same next goal as its main button.

The player is building within two inputs: the card, then drag the first brick. Tips appear in
the lane of the tray only when they fit and never again once done: drag a brick, turn and
place it, pick a toy, tap a brick, start the wave, build a longer path (wave 2), upgrade a
toy (wave 3), lift a brick (wave 4, the one that does the least rattles), the room will move, the door opens
(wave 8), the first woodworm (the brick it wants knocks and is marked). The tray always says what the next step is and why
a placement is refused.

## Look and sound

- **Night in the room.** A real room after dark, seen like a photo of a miniature: one warm lamp and
  moonlight, nothing flickers. The rug is the brightest and clearest place, the room around it is dim
  but has depth and things to find. For grown-up players: no smiles, no candy colors, no blood.
- 3D with a fixed tilted camera, all meshes and shaders generated in code. The bricks are old: dull
  colors, scratches, chipped edges, dust. Six colors that also differ in brightness, and each has its own stud
  (plain, ring, slot, cross, hole, triangle), so they can be told apart without color.
- The toys were played with by three generations: chipped tin, brass, turned wood, cracked clay. Every
  one stands on a round foot, gold or silver by its branch.
- The bugs are real insects: jointed legs, feelers, wing cases, a dark edge so they stand out from
  bricks and toys at once.
- Bedroom: a worn oriental rug, dark panelling, the lamp over the rug, the moon in the window. Kitchen:
  a checked cloth on stone tiles, old cupboards, a stove, a cellar lamp. Bathroom: a bath mat on
  worn tiles, the tub on its feet, a cold lamp over the mirror, a frosted window. Attic: a patched quilt on raw boards,
  trunks and covered furniture under the rafters. Garden: a blanket on the grass, a lantern on the
  fence, the hedge and one lit window of the house.
- **Bugs first while a wave runs.** Bricks, toys and the floor lose color and light for the
  time of the wave and get them back after it (the global shader value `calm`). Bugs keep their
  colors and are drawn with a dark edge, champions with a golden
  line, bosses with a red rim and their health in the tray.
  **Every toy stands on a dark tile with a pale edge**, so its shape never runs into the studs of the brick below;
  in a wave bricks lose half of their brightness, their wear and most of their shadow, bugs get an edge of light.
  They step back only as far as there are toys (`RoomView.hush`, the full measure from fourteen on): five bricks on
  an empty rug keep their colors.
  A bug in a crowd has no health bar (champions and bosses always have theirs), and effects get
  smaller and fainter the more bugs are on the rug.
- **A heap is a number.** Where five or more bugs of a kind walk in one cell they are drawn as one
  bigger bug with a badge that counts them (`BugGangs`), three of nine legs are not to be told apart. One body
  stands for up to 24, the number grows with the count. In a heap the backs are one even dark, every body has a
  pale line around it, and the floor under the heap is softly lit (`HeapLight`), so a pile reads as single bugs.
  When the leader pops the next one leads. Only the picture: the sim knows every bug by itself.
- **No bug walks unseen.** A bug behind a toy or a brick shines through it as a flat sticker with a
  dark edge (`xray.gdshader`). Over every door stands how many bugs still come through it, before a
  wave all of the next one; the door fades when nobody comes any more.
- Interface: thin and sober. Slate panels, bone text, lamp gold for the main action and the focus, brick
  red for warnings. Font: Overpass.
- **A toy in the tray stands in its own lit niche with its name under it**, on every screen size. A narrow niche
  uses the short name (Soldier, Cannon), the full one is on the card of the toy, on hover, on focus and while it is held.
- A brick drops, squashes, puffs dust and clicks. Toys turn, recoil and wobble. Bugs move
  their legs and wings, get a little lighter when hit and pop into bits.
- The picture never shakes. While a wave runs the camera stands still: a hit is shown by the thing
  that is hit (recoil, dust, a ring), small and in its place. Time slows only for the fall of a
  boss. With thirty toys on the rug the picture has to feel calm.
- Nothing large pumps, blinks or runs without a reason. What stands still while a wave runs: the
  chevrons of the way, the foot of every toy, the rings at the doors and at the toy box. What
  changes slowly: the light of the room and of the niches in the shop, the colors of bricks and floor.
  Belts run only while bugs are about. Small hits come at most seven times a second in one cell.
- The big moments are marked: an upgraded toy hops and turns once around under a beam of
  gold and three rising glass notes; a boss arrives with two deep drum hits, a red ring and
  dust at its door; a felled boss stops time for a fifth of
  a second (`HitStop`) and throws scraps of paper; a cleared wave throws them over the toy box
  (more and with a chord after a boss wave). In the closing scene every window rings its own
  note as it lights, golden ones sparkle, fireflies drift over the lawn and the camera comes
  slowly closer.
- While building, the way of the bugs is drawn as chevrons with a dark edge, the way with the
  held brick in blue over it, and the reach of a toy as one thin pale line between two dark ones
  (`ring.gdshaderinc`), so both read on the light rugs and nothing inside the circle is tinted. Marbles and planes in flight cast a soft
  spot on the floor. The corners of the room view are a little darker.
- Sound is synthesized (`SfxVoice`: tones, struck tin, glass and wood, filtered noise). Every toy
  has its own material: a cork, tin beeps, a paper flutter, a glass marble on wood, a spring, a
  whistle, a croak. Bugs pop by family (pip, tick, puff, crack, buzz, squish, zip), every boss
  has a call when its wave starts (`ToyRoomSounds`). Every sound has a fixed peak, the same sound
  cannot repeat faster than its gap, and the more plays at once the quieter each one gets, so
  a late wave at 2x speed does not become noise. The music is composed for the game (`docs/music.md`). Reduced motion turns off hit-stop, drops and wobble.

## Next

The content of 1.0 is **not** complete. The rooms, toys and modes of the table above exist, but a run changes too
little: the waves of a room are the same every time, a brick that lies stays, and after the first waves of a room
nothing new comes until the boss. What comes next is in `docs/plan.md`.
