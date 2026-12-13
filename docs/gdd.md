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
bedroom with difficulty steps 0 to 2, the tin soldier, the water pistol, the marble cannon
with both branches each and, through the toy shelf, the robot, coin studs, carpet studs and
sticker sheet A. The full game adds the kitchen and every later room, steps 3 to 10, the
paper planes, the spinning top, the drum, the surprise box, fancy brick shapes and sticker
sheets B and C. A run of the full game that was saved cannot be continued without it.

## Scope of 1.0

The target for the first paid release. All designs, names and art are our own.

| | 1.0 | now |
| --- | --- | --- |
| Rooms with an own rule and an own boss | 5 | 2 |
| Toys with two exclusive branches | 14 | 8 |
| Kinds of bugs (without dustlings) | 16 | 10 |
| Stickers | 45 | 26 |
| Difficulty steps per room | 10 | 10 |
| Puzzle boxes (fixed bricks and toys, one solution to find) | 40 | none |
| Modes | run, endless, daily, weekly | run, daily |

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
  second hole on the left. The toy box is at the bottom.
- The first build phase gives 2 bricks, every later one gives 1. A piece that would wall
  the toy box off is refused: the ghost turns red and the tray says why.
- The last brick can be taken back (Undo) until the next one is placed, a toy stands on it or
  the wave starts. The same three pieces come back, so undo is not a reroll.
- The tray shows which bugs come next and how many. A bug met for the first time is
  introduced in the bubble with one sentence about how to fight it.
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
belts, so the number after "->" is always the walk in steps of open floor. The good maze
leads the bugs against a belt, and turns into a bad one when the belts turn: the player has
to build for both directions.

The room select screen shows both rooms with a live picture, the best wave or the wins and
the difficulty steps. The very first run skips it.

## Difficulty ladder

Ten steps per room. Every step adds one rule and keeps the rules below it. Winning a step
opens the next one in that room, a win pays 2 extra stars per step.

| Step | Rule |
| --- | --- |
| 1 | bugs have 10% more health |
| 2 | 10 lives instead of 20 |
| 3 | both holes are open from wave 3 |
| 4 | cleared waves pay 30% fewer coins |
| 5 | every 12th bug is a golden champion with 2.5 times the health (and twice the coins) |
| 6 | bugs walk 8% faster |
| 7 | two bricks and two stickers to choose from instead of three |
| 8 | the boss already visits in wave 10, with 35% of its health |
| 9 | toys and upgrades cost 10% more |
| 10 | two bosses come in wave 20, the second with 80% of the health |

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
| Surprise box | 110 | one huge punch at the toughest bug close by, ground only | Boxing glove: throws it back 3 to 5 cells | Confetti: the punch hits the whole group |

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

Hit points grow with the wave: `1 + 0.1 s + 0.012 s^2 + 0.003 s^3` with `s = wave - 1`.
Stuns do not stack: after one a bug cannot be held for twice its length, and bosses only
feel a third of it.

## Stickers

One of three after waves 2, 5, 8, 11, 14 and 17. They last for the run. 26 of them, and
almost all change a rule, so a choice shows on the rug.

- Base (9): gold star (10 coins for every 10th pop), sharp pencil (the first hit on an
  unhurt bug counts double), rubber band (half a cell more reach), wind-up key (double speed
  in the first 8 seconds of a wave), plaster (2 lives now, 1 after every clean wave), spare
  bricks (2 now), and the crayons: toys on red bricks hit 50% harder, on blue ones reach one
  cell farther, on yellow ones shoot 40% faster.
- Sheet A (5): sticky tape (slows last three times as long), piggy bank (10% interest after
  a wave, 40 at most), big marbles (blasts 40% wider), domino (a toy with two neighbours
  hits 25% harder), lone knight (a toy without neighbours hits 60% harder).
- Sheet B (6, full game): bubble gum (every 5th bug is slow for good), glitter (every 6th
  shot hits three times as hard), price tag (the first toy of every build phase costs half),
  wet paint (slowed bugs take 30% more), jam jar (every 4th pop leaves a puddle), guard dog
  (throws out the first bug that gets through in each wave).
- Sheet C (6, full game): firecracker (every 8th pop explodes), night light (toys within 4
  cells of the toy box shoot 60% faster), fly paper (flyers 30% slower, every toy can hit
  them), can opener (no armor, no shells), moving box (toys sell for the full price),
  treasure map (a coin per step of the shortest path after every wave).

## Meta: the toy shelf

Every run earns stars: one per two cleared waves, five for a win, up to four for lives kept
and two per difficulty step of a won run. Stars buy permanent unlocks: coin studs 3, robot 6,
carpet studs 8, sticker sheet A 10; in the full game also spinning top 9, paper planes 12,
fancy bricks 12, drum 12, surprise box 14, sticker sheet B 15 and sheet C 18. A first lost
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

The player is building within two inputs: Play, then drag the first brick. Tips appear in
a bubble over the rug only when they fit and never again once done: drag a brick, turn and
place it, pick a toy, tap a brick, start the wave, build a longer path (wave 2), upgrade a
toy (wave 3), the door opens (wave 8). The tray always says what the next step is and why
a placement is refused.

## Look and sound

- Low-poly 3D, a fixed tilted camera, all meshes generated in code. Glossy plastic bricks
  with studs. Bedroom: a woven rug with a window light patch, wooden boards, the bed, the
  red toy box. Kitchen: a picnic cloth on blue tiles, cupboards, a picnic basket, fruit,
  cereal and a spoon.
- Bugs have a dark outline, champions a golden one, so a crowd stays readable on a phone.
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

Endless mode, puzzle boxes, the weekly run and three more rooms. See `docs/plan.md`.
