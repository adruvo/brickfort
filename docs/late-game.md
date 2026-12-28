# Hours five to twelve (0.31.0)

The second audit gave the hours after the ending 62 points: goals enough, but no new thought. This page says what changes
how one builds after the ending, who is still to be met, and how it is measured.

## What was wrong

After the ending everything gets harder and nothing gets different. A step, a night and a promise are won with the same
floor: one long lane, folded around the middle, with the strong toys at the fold. Whoever has built that floor twenty times knows it.

A good floor stands on four things that were true in every run:

| Always true | So the best floor is |
| --- | --- |
| The way goes from the hole to the box | one long lane |
| A toy sees in a circle | a fold with toys in its middle |
| Any brick carries any toy | bricks are walls, their color is nothing |
| A place that kills today kills tomorrow | one killing place, upgraded until the end |

## The whims of the house

After the ending the house has whims. Each one takes away one of the four sentences, in a normal run of a room that was won.
None of them is "more health": what the bugs gain or lose in health only evens the whims out (`WhimCatalog`, `TdWhims`).

| Whim | What is different | Which floor is wrong now, and what is right |
| --- | --- | --- |
| **The biscuit** | A biscuit lies near a hole. Every bug on foot fetches a crumb first; with it, it is well again, fast and tough, and goes to the box | The strong end in front of the box. The way from the hole to the biscuit has to do the work |
| **The quarrel** | Toys that stand side by side work at a third of their pace | The cluster at the fold. One toy for every brick, and more bricks along the way |
| **The moonlight** | Toys are awake on blue, green and purple bricks only, on the others they drowse | "Any brick carries any toy". The pale bricks are walls, the dark ones have to lie where it counts |
| **The scent** | Where most bugs fell in the last wave the next ones run and hardly feel a hit | One killing place. Two or three that take turns, or toys that are carried on |

- **It wakes half way.** A whim that is new to the player sleeps until wave 11. Two waves before the house stirs and says what will come;
  when it wakes, three lifts are free. So the floor that was right all evening has to be turned over, and nobody is asked to plan for a rule that was never seen.
- **Where they are met**: every second run after the ending the big card brings one, in turn with the first evening of a late bug. From then
  on it stands in the row of promises of every room (a promise, or one or two whims) and is awake from the first wave. No new menu.
- **Two at once**: when all four were met, the card pairs a whim that is awake from the start with a second one that wakes half way. Six pairs.
- **The long night** from the second one on bends rooms with whims that were met, beside the rules out of the weekly run.
- Whims are a kind of goal of their own (`Falls`): lost twice, the next one comes softer, as everything on the road.
- The biscuit does not come to the garden: there the box moves already.

**Two that did not work.** *The keyhole* (toys see along their row and column) and *the spyglass* (far, but nothing close) changed nothing: in a maze
of rows every place sees enough, and a bot that did not know them won as often as one that did. *Two shifts* (half of the toys awake in turn) was only
hard. They were taken out again.

## Somebody new between hour eight and twelve

Designed, **not built**: Brickfort rests after 0.31.0 (`docs/plan.md`). Three more late arrivals, each of them against a habit:

| Who | What it does | Against |
| --- | --- | --- |
| **Dragonfly** | flies to the strongest toy, sits down on it and it is silent until somebody else shoots her off, or a flick does | one strong toy that carries the run |
| **Stick insect** | is seen only from close by: toys farther than a cell and a half look past it | long reach, a sharpshooter in the corner |
| **Ant lion**, guest | digs in in the middle of the way and draws every shot within three cells while the others walk past | everything on the first in the lane: splashes and a second place |

## How it is measured

`tools\road.cmd 6 hours-12 each`, with and without `novice`: six players each, every wait over 20 minutes with its minute.
`tools/whims.gd -- N` (headless): every whim in every room by a bot that builds for it, by the same bot with its usual floor, and by a novice; `pairs` for
two at once, `plain` for the same runs without one.

- nobody waits over 20 minutes for something new up to hour twelve;
- no kit wins more than 60% of the late runs;
- novices win at least 15% of what comes after the ending;
- a whim is worth its place only when the usual floor loses with it: the same bot that does not know the whim has to win clearly less.

Runs won with the whim awake from the first wave (5 to 6 seeds in every room that has it):

| Whim | A floor built for it | The usual floor | Novice |
| --- | --- | --- | --- |
| Quarrel | 72% | 25% | 0% |
| Moonlight | 70% | 40% | 7% |
| Scent | 70% | 57% | 13% |
| Biscuit | 57% | 60% | 17% |

**The biscuit misses the last goal.** It changes the way and what is seen, but the usual floor wins with it as often as one built for it. It
stays as the gentle first whim, the one novices win most; it is not proof of a new thought, and three rounds of tuning did not make it one.

Twelve careers of twelve hours on the finished 0.31.0, against the same careers without whims:

| | Novices before | Novices now | Good before | Good now | Goal |
| --- | --- | --- | --- | --- | --- |
| Waits over 20 minutes, six players | 48 | 29 | 61 | 40 | 0, **missed** |
| Longest wait | 31 min | 31 min | 44 min | 44 min | 20, **missed** |
| Goals reached after the ending | 37% | 36% | 61% | 62% | novices 15% |
| Whims won on the road | - | 31% | - | 54% | |

No kit has more than 37% of the late wins of either group. The best one wins 71% of its own late runs with a good player (10 of 14) and 56% with a
novice (15 of 27); the choice of the kit is not decided, but a good player can lean on it.
