# Toys that act together

Fourteen toys in the tray are a list. Six are a plan. And a plan needs toys that are more than their sum: five pairs do
something together that neither of them can do alone, and each of them asks for a place in the maze.

## The kit of six

- **Six toys go along.** The rest stays on the shelf for this run. The page lies on the rug before wave 1, with the
  room, its bugs and its rule beside it.
- **One press is enough.** Six toys are chosen already: the last kit, or the first suggestion. Four suggestions, one for
  each way to win, lie beside them; one press takes one.
- **Nothing to choose, no page.** Who owns six toys or fewer takes all of them. That is so in the first runs of every
  player, so the page comes with the seventh toy, after the fourth run (`docs/road.md`).
- **The first pair is there at once.** Everybody starts with the marble cannon and the water pistol, and the first
  gift is the spinning top or the robot: whichever is taken, a pair can happen from the second run on.
- **No dead kit.** A kit needs a toy that reaches flyers and hurts them, three that hurt at all, and one of those for 95
  coins or less. The page says what is missing, and the suggestions always have it.
- **A pair that is known** is tied together on the page when both of its toys are in the kit.

| Mode | Kit |
|---|---|
| Normal, ladder, endless | Six of the toys that are owned |
| Weekly | Six of all fourteen, for everybody |
| Daily | The box of the day is the kit. It always holds one whole pair |
| Long and short night | Packed before the first room, for the whole night. The suitcase carries the toys themselves |
| Puzzle boxes | None: every box brings its toys |

## Five pairs

Every pair was asked three questions. Does it change where the brick and the toy go? Is it seen without reading? Is it
still special in minute 200?

### Water pistol and robot: the spark

Who was hit by water stays wet for 3 seconds. A beam that meets a wet bug **jumps on to the next wet bug** within 1.6
cells, up to 8 times, and loses 15% of its strength each time.

- *Where:* the beam goes straight, the spark goes around corners. So the water stands up the way, and the wet queue is
  as long as the lane between the two. A robot that sees one cell of the lane reaches all of it.
- *Seen:* a white and blue line from bug to bug.
- *Minute 200:* it depends on the queue. A thin wave makes one jump, a jam lights up a whole lane.

### Paint pot and train: the painted track

A train that rams a painted bug **takes the paint along**: everybody it meets after that is painted, and the rails behind
it stay wet for 4 seconds and paint who steps on them.

- *Where:* the train rides from the box end against the bugs. The pot belongs at the first cells of its ride, and the
  longer the lane behind it, the longer the track.
- *Seen:* a stripe of color along the way.
- *Minute 200:* the shape of the stripe is the shape of the maze.

### Clay and magnifier: the pot

A magnifier that shines on somebody **fires a lump of clay** in its reach within 1.5 seconds. It becomes a pot.

- **There is another way:** the pot closes the cell for 5 seconds and the bugs walk around. Only one such pot stands at a
  time, and 8 seconds pass before the next.
- **It is the last way:** the pot does not close it. It stands there until somebody bumps into it, then the shards hit
  everybody within 1.2 cells for two and a half times the damage of the clay.
- *Where:* this is the pair that rewards **two ways** of nearly the same length, which no other toy does. The pot
  sends a wave that is halfway through back around the block.
- *Seen:* a clay pot with a glowing rim grows on the lane, the chevrons turn.
- *Minute 200:* it is the one toy that builds in the middle of a wave.

### Top and marble cannon: the whip

A marble that lands within reach of a top **is whipped on**: it rolls 7 cells along the way, to the side with more bugs,
and hits everybody on the floor once for 80% of its damage. A top can do it once in a second.

- *Where:* the top stands at a corner, the cannon where it sees that corner. Neither has to see the lane the marble
  then rolls down.
- *Seen:* the marble does not burst, it shoots around the corner.
- *Minute 200:* every corner of the maze is a new alley.

### Surprise box and frog: the catch

A bug that a surprise box throws past a frog is **caught in flight**, whatever health it has left. One for each tongue
in every throw, also while the frog chews; then it starts to chew anew. No bosses, no closed shells.

- *Where:* not beside each other. A box throws 5 cells back up the way, so the frog waits where the flight goes by, and a
  longer throw needs another place.
- *Seen:* a bug sails through the air, a tongue takes it.
- *Minute 200:* it is the only thing that takes a beetle with full health, and it stays a joke.

### Cut from the audit

**Drum and surprise box** (the box springs on every fourth beat) fails the first question: a drum already stands beside
the toys it hurries, so nothing on the rug would change. It would only be a faster box. The surprise box and the frog took its
place, and with it the hunters have a pair of their own.

## Found by playing

Nothing in the game announces a pair before it happened. The first time in a profile the picture of both toys comes up
with the name of the pair, once; after that it is only seen and heard. The shelf has a row with five places: two dark
outlines and a question mark until the pair was found, then its picture, its name and its rule in one sentence.
A pair that is not found yet is never hinted at by name, only by the number of empty places.

## Four ways to win

| Build | Maze | Kit | Pair |
|---|---|---|---|
| The long way | as long as it gets | soldier, water, doll, robot, marble cannon, clay | the spark |
| The killing corner | wound around the middle | soldier, top, marble cannon, water, train, paint | the whip, the track |
| The wall | one long straight lane before the box | soldier, clay, magnifier, water, planes, train | the pot |
| The hunters | short, open, toys at the flight lanes | soldier, water, frog, surprise box, planes, drum | the catch |

**What the page says** (`KitBoard`, 0.26.0). Under the tiles stands every bug of the room with the packed toy that answers it best
(`ToyFacts.ANSWERS`), or a red ring when none is a good answer. Below, what a kit should have, with a tick or a cross: a cheap
start, something that slows, flyers, crowds, hard shells (`KitCatalog.Need`). The first cross names the toy that
would help. It is advice: only the holes above that lose every run stop the button.

## With the maze that moves

The rules of the lift, the woodworm and the moving room are in [moving-maze.md](moving-maze.md).

- **A lifted brick** carries its toys, so a pair can be carried as a whole or put together late: a frog on a brick is moved
  to where the flight goes by, for nothing once in every build phase. Every pair is asked by distance each time and
  never remembered between two toys, so it works from the new place at once.
- **A gnawed brick**, or one the room pushed out, takes its toys out for the rest of the wave: the pair stops there. What it
  left on the rug lives out its seconds: the track dries, the pot bursts, the marble rolls to the end of its way. When
  the brick is laid again the toys stand on it as they were, and the pair with them.
- **A pot is a wall for some seconds** like the beach ball is one for some waves: a closed cell of `TdGrid`, and
  `floor_changed()` tells everybody. When a brick falls or a hole opens the pot is asked again, and bursts if it would
  now close the last way.
- **The worm and the pot**: a worm gnaws bricks, never a pot, and a pot does not change its mind. It keeps to the brick
  that is marked and only looks again when the pot is gone. So the marks of the build phase stay true.
- **Nothing of a pair is saved**: runs are saved between two waves only.

## Measured

**0.26.0, all five rooms**, step 3, `mazer`, 16 runs a room (`tools\balance.cmd 16 rooms step-3 mazer kits-...`). Up to 0.25.0 the four
were judged in the bedroom alone, and that was wrong: over all rooms the long way won 20%, the wall 36%, the
hunters without water about 29%. The order counts, a bot buys in it.

| Build | Bedroom | Kitchen | Bathroom | Attic | Garden | All |
|---|---|---|---|---|---|---|
| The long way | 38% | 38% | 38% | 50% | 38% | 40% |
| The killing corner | 31% | 38% | 44% | 44% | 44% | 40% |
| The wall | 44% | 69% | 63% | 31% | 38% | 49% |
| The hunters | 50% | 56% | 50% | 63% | 31% | 50% |

Before that, 2026-12-27, bedroom, cards by coin, `mazer` and `focus` together, 0.23.0 with the longer road.

| Build | Step 3 | Step 5 | Its pair happened in (steps 3 and 5) |
|---|---|---|---|
| The long way | 49% | 23% | spark: 149 of 160 runs |
| The killing corner | 49% | 21% | track: 137 of 160, whip: 90 of 160 |
| The wall | 48% | 26% | pot: 158 of 160 |
| The hunters | 49% | 26% | catch: 138 of 160 |

- **Runs per number**: 80. Such a number may be off by 5 points either way, so the four are as good as equal.
- **Every toy as the favourite** on step 3 (every second toy bought, drum and paint pot every fourth, because they only help
  others), 48 runs each, the train 96: 28% to 56%, 43% on average. The train (28) and the doll (29) are the lowest, the
  soldier (56) is the highest.
- **In the kits**: every toy is in at least one of the four suggestions, so in a quarter of the kits or more.
- **A judge of cards**: who tries both cards wins 63% on step 3, who always takes the plainer one 49%. With twice the gift
  the hard card brought nothing (54 to 52), so it gives three times the gift now.
- **A new player** in a room that was never won (`novice learning rooms kit`, 40 runs a room): 65, 53, 35, 45 and 55%. In the
  bathroom and the garden the dealt waves are softer for them (`Evening.NEW_ROOM`).
- **Careful players got no easier game**: with a kit and cards by coin they win 35% on step 3, with all fourteen
  toys at hand 55%. Six toys leave holes, and the pairs are what fills them.
- **The road** (`tools\road.cmd`): eight `mazer` see the ending after 9 to 13 runs, 11 in the middle, as in 0.22.0. Eight `novice`
  need 12 to 21, 15 in the middle (0.22.0: 12 to 17, 14 in the middle). Two of them waited 46 and 51 minutes for
  something new before the first win in the garden.
- What bots do not say: whether people find the pairs, and whether they still smile at them after ten runs.

## Names

`PairCatalog` (src/data) has the pairs, their toys and numbers, `TdPairs` (src/sim) is what they do, owned by
`TdCombat.pairs`. `TdKit` (src/sim) is the choice of six, `KitCatalog` (src/data) the four suggestions. Events: `PAIR` when
a pair happens, `SPARK` for one jump.
