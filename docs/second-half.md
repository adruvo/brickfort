# The second half (0.27.0)

After the garden is won the house has been seen. This page says what is still new after it, and in
which order it comes. Everything here waits until the ending: nobody speaks of it before.

## The rule

About once an hour something comes that nobody has seen. Three things take turns:

| What | When | Where in the code |
|---|---|---|
| The cellar, a sixth place | the door opens with the ending, at 10 keys | `RoomCatalog`, `TideCatalog`, `CellarDecor` |
| Four bugs and two guests | one after the other, a new one every 2 runs | `LateCatalog`, `TdLate`, `SextonAct`, `LateBook` |
| A second boss for each old room | in the first run there after the ending, then in turns | `WaveTable.with_second_boss`, `LateBook` |

They come in normal runs only. The daily, the weekly, nights, endless runs and the puzzle boxes stay
as they are: their floors and scores are compared between players.

## The cellar

**The rule nobody knows from upstairs: the floor changes.** Water comes in from one side, in a
straight line, and stands somewhere else after every second or third wave. The seed picks the side (front,
back or right). As soon as one tide is over the floor shows the next one: blue strokes where the water
will come, sand-colored dashes where it will leave, a chalk line at its end and the wave after which it
moves (`TdMoves.next_tide`).

- A bug wades at half its speed. Water is a slow lane, and the way of the bugs counts it double.
- A toy under water is silent and carries a sign, a drop struck through. The water pistol and the
  frog do not mind.
- Bricks can be lifted with their toys, so the player follows the shore line or builds where it is
  always dry.
- The water strider lives here: slow on the floor, fast on the water.
- The boss is the great diving beetle: under water it hardly feels a hit.

So the same wall is good in one wave and useless in the next. No other room asks for that: the ball
takes one place, the plug and the trapdoor move the entry, the wagon moves the end.

Why not a staircase over two floors: the camera stands still and shows one rug. Two floors would need
a second picture, and a phone has no room for it.

It looks like what it is: old bricks, a vault, a boiler with a glow behind its door, coal, barrels,
one barred window at the height of the street. The floor is one worn stone for every cell, with four
grates and a gutter, and puddles the last tide left. The water is a teal sheet with slow ripples: it mirrors
the fire of the boiler, ends in a bright wet line, draws rings around everything that stands or wades in it
and leaves a dark wet floor behind. Studs are seen through it. It moves only between two
waves. Where bugs wade, the water around them is lit as well (`HeapLight`). The window of the cellar at the foot of the house (`HouseView`) is dark until it is won. The
sixth window is not needed for the golden house.

Three promises: no toy stands under water when a wave begins (`dry_guns`), no water pistol and
no frog, the two that work under water (`landlubbers`), a brick that lies is never lifted (`hands_off`). The keepsake is
a candle end: every toy sees half a cell farther and is 15% slower.

## Late bugs and guests

| Runs after the ending | Who | What it asks for |
|---|---|---|
| 0 | Slug | a trail that makes everybody behind it 40% faster: pop it early |
| 2 | Mantis, guest | eats the bugs beside her and keeps their health: pop her before the crowd |
| 4 | Click beetle | jumps over a wall once when it is hurt: walls two thick, or one strong hit |
| 6 | Sexton beetle, guest | comes late and raises who fell where he walks: pop them elsewhere |
| 8 | Shield bug | halves the hits on its neighbours: pop it first |
| 10 | Bombardier beetle | blinds toys within 1.7 cells when it is hurt: hit it from afar |

The newest one is in every run until the next arrives: a bug takes 35% of the first free crowd from
wave 7 on, a guest is the guest of that run. The older ones come by chance (55% of the crowds). The
page after a run names who has crept in.

## Second bosses

What every boss asks of the player during the fight is in [bosses.md](bosses.md).

| Room | First | Second | What the second does |
|---|---|---|---|
| Bedroom | ant queen | bed bug | drinks from the closest toy, which falls asleep; splits in two at half its health |
| Kitchen | roach king | blowfly | flies over the maze, sits down in between |
| Bathroom | centipede | giant pill bug | rolls up again and again, fast and nearly safe |
| Attic | stag beetle | house longhorn | creaks, and all the others run |
| Garden | dung beetle | mole cricket | digs a few cells on every 8 seconds, far under the maze three times |

Early guests and the first of two bosses on the high steps of the ladder stay the first boss.

## Numbers

For novices, 48 runs each (0.29.0): with the next tide marked on the floor 35% while the room is new, 29% on the same seeds
when only the next wave shows it. Once the lessons are over 17% against 13%, as in the garden (17%) and the attic (10%). Without any
drowning 38%: the warning has given what it can. Lifting the bricks that would drown made it worse (17%).

**0.30.0**, 48 runs each and the same bot without a hand: garden 21, attic 8, cellar 15% with a gold pennant on the toy the floor lacks
(`TdCounsel`; the novice heeds it six times out of ten). With the two gifts that are packed for the attic and the cellar before the first try
(`HelpParcel.PACKED`) attic and cellar 23%. With a hand that flicks and answers the bosses: garden 33, attic 25, cellar 33%
(measured before a toy's hold stopped spoiling the moment).
48 runs are good for about six points either way.

The cellar, step 0, 16 runs: the building bot wins 88%, while the room is still new to it 100%; novices 13% and 19%. In the first
runs there the water comes two rows less far, until the room is won once. The late bugs and second bosses together change what
the bots win in the old rooms by a run or two of twelve, up or down.

See the end of [road.md](road.md) for what `tools\road.cmd` measured.
