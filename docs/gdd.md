# Brickfort: game design

## One line

On a bedroom rug you snap toy bricks into a maze while ants march toward the toy box, and
the toys you stand on the bricks shoot.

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
| Model | free: the bedroom with a limited toy set; one unlock, about 6.99 USD | 9.99 USD, a demo with the free content |
| Input | touch | mouse, keyboard, gamepad |

Both come from one build and one layout system. Free and demo players get the whole
bedroom run, the tin soldier, the water pistol, the marble cannon and, through the toy
shelf, the robot, coin studs, carpet studs and sticker sheet A. The full game adds the
paper planes, fancy brick shapes, sticker sheet B and every later room.

## The run

One room is one run: 20 waves, 15 to 20 minutes at 1x speed, with a 2x button.

```
build phase                               wave
  pick 1 of 3 brick pieces (or skip +12)    bugs walk the shortest path
  place it: ghost, path preview, confirm    toys shoot, bugs drop coins
  buy, upgrade, sell toys                   a bug in the toy box costs lives
  after waves 2, 5, 8, 11, 14, 17:          toys can still be bought and upgraded
    pick 1 of 3 stickers                  wave cleared: bonus coins, next build phase
  press Start wave
```

- The rug is 11 x 15 cells. Bugs enter from under the bed (top) and, from wave 8, also
  through the gap under the door (left). The toy box is at the bottom.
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

## Toys

Toys stand on bricks, one per cell. Each has two upgrades. A toy bought in the current
build phase sells for its full price (an undo), later for 60%.

| Toy | Cost | Role | Level 1 / 2 / 3 |
| --- | --- | --- | --- |
| Tin soldier | 50 | quick single shots | 8 / 13 / 21 damage, every 0.6 to 0.4 s, range 2.6 to 3.2 |
| Robot | 120 | slow beam through a whole line | 42 / 70 / 115 damage, every 2.2 to 1.7 s |
| Water pistol | 60 | little damage, slows by 35 / 45 / 55% | every 0.3 s, range 2.2 to 2.7 |
| Paper planes | 95 | very long range, small splash, hits wasps | 28 / 46 / 74 damage, range 5.5 to 6.6 |
| Marble cannon | 100 | lobbed splash, cannot hit wasps | 23 / 38 / 60 damage in a 1.1 to 1.45 radius |

## Bugs

| Bug | Hit points | Speed | Notes |
| --- | --- | --- | --- |
| Ant | 18 | 1.1 | the swarm, walks in lines |
| Spider | 14 | 2.0 | fast |
| Dust bunny | 85 | 0.7 | tanky, splits into 2 dustlings, costs 2 lives |
| Beetle | 70 | 0.8 | armor 5: weak shots barely scratch it, costs 2 lives |
| Wasp | 30 | 1.35 | flies straight over the bricks |
| Ant queen (boss, wave 20) | 1700 | 0.42 | armor 3, lays 2 ants every 6 s, costs 10 lives |

Hit points grow with the wave: `1 + 0.1 s + 0.012 s^2 + 0.003 s^3` with `s = wave - 1`.

## Stickers

One of three after waves 2, 5, 8, 11, 14 and 17. They last for the run.

Base: gold star (+25% coins), sharp pencil (+15% damage), rubber band (+12% range),
wind-up key (+15% fire rate), plaster (+5 lives), spare bricks (2 extra bricks now).
Sheet A (toy shelf): sticky tape (slows last 60% longer), piggy bank (+20 coins per wave),
big marbles (+30% splash). Sheet B (full game): bubble gum (bugs 10% slower), glitter
(12% chance of a double hit), price tag (15% cheaper toys).

## Meta: the toy shelf

Every run earns stars: one per two cleared waves, five for a win and up to four for lives
kept. Stars buy permanent unlocks: coin studs 3, robot 6, carpet studs 8, sticker sheet A
10, paper planes 12, fancy bricks 12, sticker sheet B 15 (the last three need the full
game). A first lost run usually pays for the first unlock, so the first reward comes
within minutes; inside a run the first sticker comes after wave 2, about two minutes in.

## Daily run

One seed per UTC date. Everyone with the same edition gets the same toy set (everything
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
  with studs, a woven rug with a window light patch, wooden floor boards, the bed with its
  blanket, the door gap, the red toy box, loose toys and crayons around the rug, dust motes.
- Palette: cream paper UI, ink plum text, brick red for the main action, toy primaries on
  the rug. Font: Fredoka.
- A brick drops, squashes, puffs dust and clicks. Toys turn, recoil and wobble. Bugs move
  their legs and wings, flash when hit and pop into bits.
- Sound is synthesized: brick click, a shot per toy, pop, leak, coins, wave jingles and a
  music box loop. Reduced motion turns off shake, hit-stop, drops and wobble; the screen
  shake setting scales the shake.

## Not in the slice

More rooms (kitchen, garden), more bosses, more toys, an endless mode, cloud save, real
store pages. See `docs/plan.md`.
