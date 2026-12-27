# The road

What a player gets and wants, from the first run to the fortieth. Until 0.21.0 the shelf sold toys for stars, one
win opened five things at once, and the ending came after six runs with 8 of 14 toys. This page is the plan; what
was measured stands at the end.

## Three things move the player on

**A toy after every run.** Whoever cleared five waves, won or lost, picks one of two toys. The other one waits and
comes back two runs later. The order is fixed, so that the next room gets its answer and two toys of a pair meet
early. The last two come together and the ending is worth two gifts: whoever has seen the ending has all fourteen toys.
No toy has a price any more. The shelf sells studs, fancy bricks and sticker sheets, and for longer.

**Keys open the doors.** Every *new* thing done gives one key, and never twice:

| A key for | How often |
| --- | --- |
| the first win in a room | 5 |
| a deed | 15, three in every room |
| the short night, held | 1 |

A run that brought nothing new but got past eight waves leaves **half a key**. So nobody is stuck: who cannot win
a room is let through it after the second evening, and who wins goes on by doing other things and not the same
one again.

| Door | Keys |
| --- | --- |
| Kitchen | 1 |
| Bathroom | 3 |
| Short night | 4, and the bathroom was played |
| Attic | 5 |
| Garden | 8 |

**A deed is a promise about the maze.** It is chosen before a run in a room that was won. The run is the same,
the promise is not: *the way never has more than 30 steps*. It is looked at when a wave starts, never in between, so
the worm and the room cannot break it. The HUD shows how it stands while building, the rug has it in chalk, and the
start button warns once before a wave that would break it. A broken deed is only that: the run goes on.

| Room | Deeds |
| --- | --- |
| Bedroom | the way never longer than 30 steps; the middle of the rug stays free; no two bricks touch |
| Kitchen | no way touches a belt; the side in front of the pantry stays free; the edge of the rug stays free |
| Bathroom | both ways go through the pipe; a strip across the middle stays free; the side beside the tub stays free |
| Attic | both ways equally long; a strip under the beam stays free; one end of the attic stays free |
| Garden | the places around the wagon stay free; the terrace stays free; the patch beside it stays free |

"Free" means free of bricks, and the place is drawn on the rug. Each has to force another maze than the usual one, or
it goes: a bot that keeps the promise is compared with the same bot in the same run without it (`tools\deeds.cmd`), and
less than half of its way may lie on the usual way.

## Run by run

| Run | Gets | Wants |
| --- | --- | --- |
| 1 Bedroom | the first toy, a key: the kitchen | to see the belts |
| 2 Kitchen | a toy, the first keepsakes | the bathroom, one key away. Here is what a deed is |
| 3 A deed in the bedroom | a toy, the ladder and the endless run (third win), the bathroom | "the pipe ruins my maze" |
| 4 Bathroom | a toy, the kit of six becomes a choice | the short night: three rooms, two toys along |
| 5 Short night | a toy, the attic | to try the toys that never came along |
| 6 Attic | a toy | the garden, three keys away |
| 7, 8 Deeds, where the player likes | two toys, a window that is a third golden | the last door |
| 9 or 10 Garden | the ending, the last toys, the long night | the first golden window |
| 20 | one or two golden windows, long night 2, steps 2 to 4, two sticker sheets | the last sheets, the third window |
| 40 | the golden house, most boxes | step 10, night 5, the endless record |

A lost run is one evening more, so a good player needs about nine and most need ten or eleven. The menu never sends
anybody into one room three times in a row: after two evenings there it offers another door, a deed elsewhere or a box.

**What opens is spread out.** First win: kitchen and a toy. Second win: keepsakes. Third win: ladder and endless run.
Bathroom: the short night. Garden: the long one.

**The short night** is the long one for beginners: bedroom, kitchen, bathroom, six waves each, two toys in the
suitcase, the boss at the end. It teaches the best late mode before the ending and has no harder nights after it.

**After the ending** the card never offers the same thing twice in a row: a box after every other run and after every
run that brought nothing new, a long night after every seventh, and between them the ladder and the deeds. A step of
the ladder is won once for the whole house, so nobody climbs step 3 five times; the climb goes to the room that is the
farthest behind, and a lost one is offered one step lower. A deed that broke waits until four others had their turn.

**A lost run without anything new** is followed by the offer of a box, before the ending too (`NextStep`, since 0.24.0): that is
where the longest stretches came from.

**A box on the way.** One puzzle box belongs to every door and teaches the rule behind it before the player pays for
not knowing it: the belts (Treadmill), the pipe (Pipe dream), two holes around the box (Round the box), the wagon (Two
addresses). It opens with its door, whatever else was solved, and the results offer it.

**A golden window** shines for step 5, as before, or for all three deeds of its room. So the golden house can be had by
building in fifteen ways or by fighting harder bugs, and most will mix both.

## Three goals on the menu

- **This run**: the big card. One sentence, one press, and always something to play. Stars to spend are only a dot
  on the shelf.
- **This evening**: the next door and what is missing for it, later the next night.
- **This month**: the golden house, windows so far.

The two below are two quiet lines, not buttons and not a list. Nothing in them has a date, nothing runs out, and a
day without the game costs nothing.

## Old profiles

They keep everything: toys, stars, open rooms, keepsakes, ladder, endless run, night and golden windows. The save goes
from version 7 to 8 and writes down what was open (`opened`), so the new rules only ever add. Toys that are missing
come after the next runs instead of costing stars.

## What was measured

Deeds (`tools\deeds.cmd`, 16 runs each, the building bot, waves 10, 14 and 18 together). No usual run kept any of the
fifteen by chance.

| Deed | Kept | Won | Won without it | Way shared with the usual run | Two usual runs share |
| --- | --- | --- | --- | --- | --- |
| short_way | 94% | 81% | 81% | 48% | 43% |
| open_middle | 100% | 81% | 81% | 44% | 43% |
| islands | 75% | 75% | 81% | 42% | 43% |
| dry_feet | 94% | 81% | 94% | 37% | 49% |
| pantry | 100% | 88% | 94% | 48% | 49% |
| clean_edge | 75% | 56% | 94% | 36% | 49% |
| all_pipe | 81% | 75% | 81% | 42% | 41% |
| wet_strip | 100% | 81% | 81% | 47% | 41% |
| tub | 100% | 94% | 81% | 41% | 41% |
| scales | 63% | 63% | 75% | 41% | 41% |
| beam | 88% | 69% | 75% | 43% | 41% |
| half | 100% | 81% | 75% | 42% | 41% |
| parking | 88% | 69% | 81% | 41% | 31% |
| terrace | 94% | 94% | 81% | 46% | 31% |
| patch | 100% | 56% | 81% | 40% | 31% |

With a kit of six toys (0.23.0, 12 runs each, `docs/together.md`) every deed was kept in 42 to 100% of the runs and won in 25
to 67%, and shares 29 to 47% of its way with the usual run. The hardest one is now `all_pipe`: kept 42%, won 25%.

Two bots of another mood share as little as that in the bedroom, the bathroom and the attic, so the number alone proves
nothing there. What proves it is the second fact: the usual maze never keeps the promise.

Dropped with their numbers: ride every belt (65% shared), ten turns at most (69%), nobody uses the pipe (62%), a single
toy on one half (66%), no toy near the wagon (52%), two ways that never meet (39%, but nearly never won), twelve bricks
at most (68 to 83%, and it only counts something).

**0.24.0:** four promises were dull or hardly winnable and were replaced: `open_middle`, `all_pipe`, `wet_strip` and `beam`
by `handful` (at most twelve toys), `half_wound` (no toy gets its second upgrade), `two_each` (at most two of a kind)
and `four_kinds` (at most four kinds; three were won in 19% only). They ask about the toys instead of the place of the bricks. Whoever did the old
one has done the new one. Tried and dropped: at most eight toys (won 6%), no upgrades at all (19%), toys that never
stand side by side (kept 38%).

Measured again with cards and a kit of six (16 runs each, `mazer`), the deeds of bedroom, bathroom and attic:

| Deed | Kept | Won | Won without it | Way shared | Toys shared |
| --- | --- | --- | --- | --- | --- |
| short_way | 94% | 69% | 88% | 43% | 64% |
| handful | 100% | 63% | 88% | 76% | 37% |
| islands | 75% | 44% | 88% | 40% | 63% |
| half_wound | 100% | 50% | 63% | 85% | 12% |
| two_each | 100% | 50% | 63% | 50% | 32% |
| tub | 81% | 50% | 63% | 45% | 62% |
| scales | 94% | 13% | 25% | 35% | 56% |
| four_kinds | 100% | 25% | 25% | 70% | 40% |
| half | 100% | 31% | 25% | 42% | 56% |

Kitchen and garden the same way with the rules of 0.25.0:

| Deed | Kept | Won | Won without it | Way shared | Toys shared |
| --- | --- | --- | --- | --- | --- |
| dry_feet | 81% | 75% | 81% | 35% | 59% |
| pantry | 100% | 56% | 81% | 43% | 52% |
| clean_edge | 81% | 19% | 81% | 29% | 41% |
| parking | 100% | 56% | 44% | 36% | 55% |
| terrace | 100% | 75% | 44% | 40% | 60% |
| patch | 94% | 25% | 44% | 38% | 52% |

`clean_edge` and `patch` are won too rarely by the bot and are the next ones to look at.

The way (`tools\road.cmd`, the building bot follows the big card, wins and losses as they fall): eight players reach
the ending after 10 or 11 runs, one after 12, in about four hours, with all fourteen toys, never more than twice in a
row in one room. The same walk through the real menus (`tools\autoplay.cmd 1920x1080 story`) took ten runs.

**0.24.0**, eight novice bots that lose more often: the ending after 12 to 22 runs, the middle 16. The longest stretch without
anything new was 26, 30, 28, 27, 29, 23, 24 and 25 minutes, so nobody waits over 30. Before the box after a dry run two of
the eight waited 46 and 51.

Up to 0.23.0, good bots: a stretch without anything new (a toy, a door, a sheet, a deed or a step met for the first time, a new bug or card, a
box) stays under 30 minutes up to the ending, in one of eight it was 31. After it four players had one of 33 to 40
minutes, up to hour eight: the first long night, which is one sitting. Before the
rules after the ending above such stretches lasted 60 to 108 minutes.
