# Toys that act together

Fourteen toys in the tray are a list. Six are a plan. And a plan needs toys that are more than their sum: five pairs do
something together that neither of them can do alone, and each of them asks for a place in the maze.

## The kit of six

- **Six toys go along.** The rest stays on the shelf for this run. The page lies on the rug before wave 1, with the
  room, its bugs and its rule beside it.
- **One press is enough.** Six toys are chosen already: the last kit, or the first suggestion. Four suggestions, one for
  each way to win, lie beside them; one press takes one.
- **Nothing to choose, no page.** Who owns six toys or fewer takes all of them. That is so in the first runs of every
  player, so the page comes with the seventh toy, about in the fourth run.
- **No dead kit.** A kit needs a toy that reaches flyers and hurts them, three that hurt at all, and one of those for 95
  coins or less. The page says what is missing, and the suggestions always have it.
- **A pair that is known** is tied together on the page when both of its toys are in the kit.

| Mode | Kit |
|---|---|
| Normal, ladder, endless | Six of the toys that are owned |
| Weekly | Six of all fourteen, for everybody |
| Daily | The box of the day is the kit. It always holds one whole pair |
| Long night | Packed before the first room, for the whole night. The suitcase carries the toys themselves |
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
| The long way | as long as it gets | water, robot, magnifier, soldier, doll, planes | the spark |
| The killing corner | wound around the middle | top, marble cannon, water, train, paint, soldier | the whip, the track |
| The wall | one long straight lane before the box | clay, magnifier, train, planes, water, soldier | the pot |
| The hunters | short, open, toys at the flight lanes | frog, surprise box, doll, soldier, robot, drum | the catch |

## With the maze that moves

- **A lifted brick** carries its toys along. Every pair is asked anew each time by distance and never remembered between
  two toys, so a pair follows its bricks.
- **A gnawed brick** takes its toys out for the rest of the wave: the pair stops, and what it left on the floor (track, pot) lives out its seconds.
- **A pot** is a wall like the beach ball: it goes into `TdGrid` as a cell that is closed, `floor_changed()` tells everybody.
  A worm gnaws bricks, never a pot. When a brick falls or the room moves, the pot asks again if it closes the last way, and bursts if so.
- **Nothing of a pair is saved**: runs are saved between two waves only.

## Names

`PairCatalog` (src/data) has the pairs, their toys and numbers, `TdPairs` (src/sim) is what they do, owned by
`TdCombat.pairs`. `TdKit` (src/sim) is the choice of six, `KitCatalog` (src/data) the four suggestions. Events: `PAIR` when
a pair happens, `SPARK` for one jump.
