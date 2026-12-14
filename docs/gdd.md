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
   dies. Sounds are clicks, plinks and a music box.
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
with both branches each and, through the toy shelf, the robot, coin studs, carpet studs and
sticker sheet A. The full game adds the kitchen, the bathroom and the attic, steps 3 to 10, the
endless and the weekly run, the other puzzle boxes, the
paper planes, the spinning top, the drum, the surprise box, the modelling clay, the magnifying
glass, the toy train, fancy brick shapes and sticker sheets B, C and D. A run of the full game that was saved cannot be continued without it.

## Scope of 1.0

The target for the first paid release. All designs, names and art are our own.

| | 1.0 | now |
| --- | --- | --- |
| Rooms with an own rule and an own boss | 5 | 4 |
| Toys with two exclusive branches | 14 | 11 |
| Kinds of bugs (without dustlings) | 19 | 16 |
| Stickers | 45 | 36 |
| Difficulty steps per room | 10 | 10 |
| Puzzle boxes (fixed bricks and toys) | 40 | 25 |
| Modes | run, endless, daily, weekly, puzzles | all five |
| Achievements | about 40 | 31 |

Not planned for 1.0: online co-op, a story campaign, Steam Workshop.

## The run

One room is one run: 20 waves, 14 to 20 minutes at 1x speed. A button (key F, gamepad Y)
switches between 1x, 2x and 3x.

```
build phase                               wave
  pick 1 of 3 brick pieces (or skip +12)    bugs walk the shortest path
  place it: ghost, path preview, confirm    toys shoot, bugs drop coins
  buy, upgrade, sell toys                   a bug in the toy box costs lives
  after waves 2, 5, 8, 11, 14, 17:          toys can still be bought and upgraded
    pick 1 of 3 stickers                  wave cleared: bonus coins, next build phase
  press Start wave
```

- The rug is 11 x 15 cells. Bugs enter at the top and, later in the run, also through a
  second hole. The toy box is at the bottom, in the attic in the middle.
- The first build phase gives 2 bricks, every later one gives 1. A piece that would wall
  the toy box off is refused: the ghost turns red and the tray says why.
- The last brick can be taken back (Undo) until the next one is placed, a toy stands on it or
  the wave starts. The same three pieces come back, so undo is not a reroll.
- The tray shows which bugs come next and how many. A bug met for the first time is
  introduced with one sentence about how to fight it.
- News, tips, refusals and the health of a boss share one lane on top of the tray, so nothing
  ever covers the rug (`TrayBoard`). The length of the bugs' way stands in the top bar next
  to three arrows, and shows the change while a brick is held: it is what a maze is about.
- The shop shows only toys the player has. Few toys get big tiles, up to 14 still fit. A toy
  the coins do not reach has a pale tile and a red price, its picture stays readable.
- Bricks are placed only between waves, so the path never shifts under walking bugs.
- 170 coins and 20 lives at the start. Win by clearing wave 20, lose at 0 lives.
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
| Floor | a rug, warm wood, the bed | a picnic cloth on tiles, cupboards, breakfast leftovers |
| Mazing rule | none: build the longest maze | conveyor belts. No brick fits on a belt. A bug walking with it is 1.8 times as fast, against it half as fast. The belts turn around after waves 4, 8, 12 and 16 |
| Own bugs | spider, dust bunny, wasp | roach, fruit fly, snail |
| Boss | the ant queen: lays ants | the roach king: his stomp knocks toys over for 3 seconds |

The kitchen has three belt layouts; the seed of the run picks one. The path preview counts
belts, so the number next to the arrows is always the walk in steps of open floor. The good maze
leads the bugs against a belt, and turns into a bad one when the belts turn: the player has
to build for both directions.

| | Bathroom | Attic |
| --- | --- | --- |
| Opens | full game, after 10 cleared waves in the kitchen | full game, after 10 cleared waves in the bathroom |
| Floor | a tufted bath mat on pink tiles, the tub, ducks, a toothbrush glass | a patchwork quilt on dark boards, boxes, a trunk, an open hatch, evening light |
| Mazing rule | a pipe with two ends. A bug that steps on one end comes out at the other, so the pipe is a shortcut right through the maze. No brick fits on an end. One of three floors per run | the toy box stands in the middle. The second hole is at the bottom, so bugs come from both sides and the way has to wind around the box like a snail shell |
| Own bugs | silverfish, woodlouse | firefly, long-legs |
| Boss | the centipede: six tail pieces follow it, and while one is left the head feels only 30% of the damage | the stag beetle: lowers its horns and charges; whoever holds it ends the charge |

The way into the pipe counts as one step, so the number next to the arrows always tells whether the
pipe is a shortcut or not. The good maze makes its ends lie badly: one of them behind a
wall, or at the far end of a lane the bugs have to walk anyway.

The room select screen shows all rooms with a live picture, the best wave or the wins and
the difficulty steps. The very first run skips it. Before the first win in a room there is
only the rooms and the button: the ladder and the endless run appear when they open.

## The first hour

The first runs have to teach, be lost late or won narrowly, and every lost one has to bring
the next one closer. Nothing of this is hidden:

- **A gentle start.** On the steps 0 to 2 the bugs of the first nine waves have less health
  (55% of it in wave 1, all of it from wave 10 on), on the steps above 65%.
- **Why it was lost.** The results of a lost run name the bugs that got through and the one
  thing worth trying next: shooters for flyers, robots for armor, a longer way, spare coins,
  upgrades (`RunReview`).
- **Teddy's parcel.** Every lost run puts one gift into the parcel for the next run in that
  room: 2 bricks, 60 coins, a sticker, 5 lives. The results and the room select screen list
  them, a button leaves the parcel closed, the first win ends it (`HelpParcel`). Step 0 only.
- **What is next.** The results show how many stars are missing to the next unlock.

Over 64 simulated careers of a new player (starting toys, stars spent between runs) the first
run clears 15 waves on average and the first win comes in run 2; four of five have won by
run 3. `tools\career.cmd` measures it.

## Difficulty ladder

Ten steps per room. Every step adds one rule and keeps the rules below it. Winning a step
opens the next one in that room, a win pays 2 extra stars per step.

| Step | Rule | Health of the bugs |
| --- | --- | --- |
| 1 | bugs have more health | +8% |
| 2 | 12 lives instead of 20 | +8% |
| 3 | both holes are open from wave 3 | +12% |
| 4 | cleared waves pay 30% fewer coins | +12% |
| 5 | every 10th bug is a golden champion with 3 times the health (and twice the coins) | +15% |
| 6 | bugs walk 8% faster | +15% |
| 7 | two bricks and two stickers to choose from instead of three, no sticker after wave 17 | +18% |
| 8 | the boss already visits in wave 10, with 15 to 50% of its health | +18% |
| 9 | toys and upgrades cost 10% more | +18% |
| 10 | two bosses come in wave 20, the second with 55 to 90% of the health | +18% |

The rules alone do not bite equally hard. The health column evens the steps out. The bedroom
takes 1.6 times the number in the table, the bathroom a fifth of it, because the rules hurt
more where a pipe shortens every maze. The room select screen names the number of the chosen
room, so nothing is hidden.

The rooms are ordered for a good player: the bedroom and the kitchen are the easiest, then
comes the bathroom, then the attic. The last step is for experts in every room: the better of
the two careful bots wins 5 to 10 of 100 runs there (`docs/testing.md`).

## Endless run

Opens per room with its first win. It does not repeat the twenty known waves: the run starts
with 420 coins, 6 bricks and a sticker, every wave climbs like 1.6 normal ones, a sticker
comes after every second wave, the boss in wave 10 and then every 5 waves, with a second one
from wave 20. From wave 10 on the late waves return in a new order with 9% more bugs and 2% more
pace per wave. Health follows the curve of the normal run without an end, and after wave 10 the bugs
get used to being slowed, held, pushed and punched (4% per wave), so no trick holds forever.
The careful bots fall between waves 9 and 20, after about 12 minutes.

The ten best runs per room are kept in the save and shown in the room select screen and in
the results; the score also goes to the board `endless_<room>`. An endless run pays a star
per wave and opens nothing on the ladder.

## Puzzle boxes

Twenty-five handmade boxes: a floor with glued bricks, a few loose bricks, a few toys and one
wave. Everything has to be placed well, nothing can be bought, one bug in the toy box loses.
A failed try puts everything back as it was built, at once. Boxes open in order, two at a
time, so one hard box never blocks the way. A solved box pays a star, one solved without a
hint pays two. Hints come in steps: first the idea, then one spot after the other.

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

Every box has a stored solution that wins and a naive layout that loses; a test plays both,
and an empty floor loses too. `tools\puzzle_lab.gd` found the solutions and the health of the
bugs: at most 3 of 100 random layouts win (8 in the first three boxes), and at most a third of
the layouts that only look for the longest way (40% in the first box, which teaches it).

## Weekly run

Beside the daily run: one seed, one room and 2 or 3 rule twists per ISO week, the same for
everybody, with everything unlocked. One twist always helps (bricks, coins, stickers, cheaper
toys, more reach), one or two hurt (a swarm, giants, pace, few lives, less pay, no
water, champions). It can be played as often as you like; the best score counts. The results
go to the board `weekly_<week>`.

## Achievements

31, defined in `AchievementCatalog` from what the save file knows, so an old profile gets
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
| Water pistol | 60 | slows | Ice water: every 6th jet freezes | Sprinkler: wets everything around |
| Planes | 95 | very long range, flyers first | Squadron: 3, later 4 planes at different bugs | Bomber: one huge blast |
| Marble cannon | 100 | lobbed splash, ground only | Bouncer: hops on to 2, later 4 bugs | Jam marbles: a puddle that slows and hurts |
| Spinning top | 80 | hits everything next to it, ground only | Giant top: much wider | Frenzy: 4% faster with every pop until the wave ends |
| Drum | 90 | support: toys in reach shoot 25% faster | Bass drum: its beat hurts and stuns | Golden cymbals: pops nearby pay extra coins |
| Surprise box | 100 | boing! The lid waits until a bug stands right at the box, then it throws everybody around it 5 cells back the way they came, and they land hard. The same bug flies a quarter less far every time, so no box holds anybody for good. Not even a boss stays on its feet: it stumbles one step. Silverfish and the centipede cannot be thrown. Ground only | Boxing glove: throws them 7 to 9 cells | Confetti: hits harder and leaves them dizzy |
| Modelling clay | 70 | lays up to 3 sticky lumps on the way in reach; whoever steps into one is held for a moment. Ground only | Sticky clay: 4, later 5 lumps that hold longer | Cracker clay: the lumps go off and hurt the group |
| Magnifier | 90 | a steady ray that gets hotter the longer it stays on one bug, up to seven times as hot | Prism: 2, later 3 rays | Burning glass: sets bugs on fire, the fire jumps when one pops |
| Toy train | 130 | leaves the box end of the way in reach and rides against the bugs, 9 steps far, ramming everybody once and pushing them a step back. Ground only | Freight train: hits harder, pushes 2, later 3 steps | Express: leaves more often and rides up to 20 steps |

The numbers are in `src/data/toy_catalog.gd`: five columns per toy (bought, A1, A2, B1, B2).

## Bugs

| Bug | Hit points | Speed | Notes |
| --- | --- | --- | --- |
| Ant | 18 | 1.1 | the swarm, walks in lines |
| Spider | 14 | 2.0 | fast |
| Dust bunny | 85 | 0.7 | tanky, splits into 2 dustlings, costs 2 lives |
| Beetle | 70 | 0.8 | armor 5: weak shots barely scratch it, costs 2 lives |
| Wasp | 30 | 1.35 | flies straight over the bricks |
| Ant queen (boss) | 1700 | 0.42 | armor 3, lays 2 ants every 6 s, costs 8 lives |
| Roach | 44 | 0.95 | a hit makes it run 2.3 times as fast for 1.3 s, then it needs a rest |
| Fruit fly | 9 | 1.5 | tiny, flies, comes in swarms of up to 50 |
| Snail | 95 | 0.6 | the shell swallows 8 hits however strong they are: many weak shots first |
| Roach king (boss) | 1750 | 0.45 | armor 4, stamps every 6 s: toys within 2.3 cells fall over for 3 s, costs 8 lives |
| Silverfish | 24 | 1.45 | slippery: nothing slows, holds or pushes it |
| Woodlouse | 72 | 0.75 | armor 2; below 60% health it rolls up for 2.4 s, takes a fifth of the damage and rolls faster, once. Costs 2 lives |
| Centipede (boss) | 1250 and 6 tail pieces with 130 | 0.5 | armor 3; with tail pieces left the head takes 30% of the damage, without the head they run. Costs 8 lives |
| Firefly | 34 | 1.0 | flies and heals everybody around it by 6% of the full health per second |
| Long-legs | 48 | 0.6 | steps over every brick straight to the box, but every toy can hit it |
| Stag beetle (boss) | 1900 | 0.42 | armor 5, charges every 7 s at three times the pace until something holds it. Costs 8 lives |

Wide bugs (dust bunnies, beetles, snails, woodlice) walk in two lanes and keep their distance in each,
so a slowed crowd forms a queue instead of one lump.

Hit points grow with the wave: `1 + 0.05 s + 0.006 s^2 + 0.0022 s^3 + 0.00012 s^4` with
`s = wave - 1`, in the kitchen 5% more, in the bathroom 10% more and in the attic 10% less.
Stuns do not stack: after one a bug cannot be held for twice its length, and bosses only
feel a third of it.

## Stickers

One of three after waves 2, 5, 8, 11, 14 and 17. They last for the run. 36 of them, and
almost all change a rule, so a choice shows on the rug.

- Base (9): gold star (10 coins for every 10th pop), sharp pencil (the first hit on an
  unhurt bug counts double), rubber band (half a cell more reach), wind-up key (double speed
  in the first 8 seconds of a wave), plaster (2 lives now, 1 after every clean wave), spare
  bricks (2 now), and the crayons: toys on red bricks hit 50% harder, on blue ones reach one
  cell farther, on yellow ones shoot 40% faster.
- Sheet A (7): sticky tape (slows last three times as long), piggy bank (10% interest after
  a wave, 40 at most), big marbles (blasts 40% wider), domino (a toy with two neighbours
  hits 25% harder), lone knight (a toy without neighbours hits 60% harder),
  blanket (once per run 5 lives back instead of the end), coupon (upgrades cost 20% less).
- Sheet B (7, full game): bubble gum (every 5th bug is slow for good), glitter (every 6th
  shot hits three times as hard), price tag (the first toy of every build phase costs half),
  wet paint (slowed bugs take 30% more), jam jar (every 4th pop leaves a puddle), guard dog
  (throws out the first bug that gets through in each wave), twins (a toy next to one of
  its kind shoots 25% faster).
- Sheet C (7, full game): firecracker (every 8th pop explodes), night light (toys within 4
  cells of the toy box shoot 60% faster), fly paper (flyers 30% slower, every toy can hit
  them), can opener (no armor, no shells), moving box (toys sell for the full price),
  treasure map (a coin per step of the shortest path after every wave), party hat (fully
  upgraded toys shoot 25% faster).
- Sheet D (6, full game): ruler (every step of the path over 25 makes all toys 1% stronger,
  40% at most), hourglass (every 15 seconds all bugs stop for a moment), snowball (every pop
  makes all toys stronger until the wave ends, 40% at most), shiny stud (boost pads give 80%
  instead of 35%), ball of wool (held bugs take 75% more), green crayon (toys on green
  bricks slow whatever they hit).

## Meta: the toy shelf

Every run earns stars: one per two cleared waves, five for a win, up to four for lives kept
and two per difficulty step of a won run. Stars buy permanent unlocks: coin studs 3, robot 6,
carpet studs 8, sticker sheet A 10; in the full game also spinning top 9, paper planes 12,
fancy bricks 12, drum 12, surprise box 14, modelling clay 14, sticker sheet B 15, magnifier 16, toy train
18, sticker sheet C 18 and sheet D 20. A first lost
run usually pays for the first unlock, so the first reward comes within minutes; inside a
run the first sticker comes after wave 2, about two minutes in.

## After a run

The results name what is new (the kitchen, the next difficulty step) and open the
statistics: damage, share of all damage, popped bugs and help (bugs slowed or held, shots
hurried) per toy, the strongest first. Sold toys keep their numbers. In a run the tray shows
what the selected toy has dealt so far.

## Daily run

One seed and one room per UTC date (the free version always plays the bedroom). Everyone with the same edition gets the same toy set (everything
for the full game, the starting set for the free one) so scores can be compared. The score
(100 per wave, 1 per bug, 500 and 25 per life for a win) goes to the leaderboard through
`Platform.backend`.

## Onboarding

The main menu is one big card and four tiles, not a list. The card always names the next
goal and starts it: the first run, 10 waves for the kitchen, the first win, the first puzzle,
the next room, the next step, the endless run, the next box (`NextStep`). With a saved run the
card continues it. The results screen offers the same next goal as its main button.

The player is building within two inputs: the card, then drag the first brick. Tips appear in
the lane of the tray only when they fit and never again once done: drag a brick, turn and
place it, pick a toy, tap a brick, start the wave, build a longer path (wave 2), upgrade a
toy (wave 3), the door opens (wave 8). The tray always says what the next step is and why
a placement is refused.

## Look and sound

- Low-poly 3D, a fixed tilted camera, all meshes generated in code. Glossy plastic bricks
  with studs. Bedroom: a woven rug with a window light patch, wooden boards, the bed, the
  red toy box. Kitchen: a picnic cloth on blue tiles, cupboards, a picnic basket, fruit,
  cereal and a spoon. Bathroom: a bath mat on pink and white tiles, the tub, rubber ducks,
  a brass pipe. Attic: a patchwork quilt in low evening light, boxes, a trunk, an open hatch.
- **Bugs first while a wave runs.** Bricks, toys and the floor lose color and light for the
  time of the wave and get them back after it (the global shader value `calm`). Bugs keep their
  colors and are cut out like stickers: a dark line and a cream rim, champions with a golden
  line, bosses with a red rim and their health in the tray.
  Bugs on one cell share one health bar, and effects get smaller and fainter the more bugs
  are on the rug.
- Palette: cream paper UI, ink plum text, brick red for the main action, toy primaries on
  the rug. Font: Fredoka.
- A brick drops, squashes, puffs dust and clicks. Toys turn, recoil and wobble. Bugs move
  their legs and wings, flash when hit and pop into bits.
- Sound is synthesized: brick click, a shot per toy, pop, leak, coins, wave jingles and a
  music box loop. Reduced motion turns off shake, hit-stop, drops and wobble; the screen
  shake setting scales the shake.

## Next

A fifth room with an own rule and the last three toys. See `docs/plan.md`.
