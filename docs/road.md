# The road

What a player gets and wants, from the first run to the fortieth. Until 0.21.0 the shelf sold toys for stars, one
win opened five things at once, and the ending came after six runs with 8 of 14 toys. This page is the plan; what
was measured stands at the end.

## Three things move the player on

**A toy after every run.** Whoever cleared five waves, won or lost, picks one of two toys. The other one waits and
comes back two runs later. The order is fixed, so that the next room gets its answer and two toys of a pair meet
early. The last two come together and the ending is worth two gifts: whoever has seen the ending has all fourteen toys.
No toy has a price any more. The shelf sells studs, fancy bricks and sticker sheets, and for longer.

**Keys open the doors.** Every win gives one, whatever it was about: a new room, a step of the ladder, a promise, the short
night, or the same room again. A lost run past eight waves leaves **half a key**. So nobody is stuck and nobody has to do
what they do not like. Until 0.25.0 only new things gave keys, and that made the promises the main way.

| Door | Keys |
| --- | --- |
| Kitchen | 1 |
| Bathroom | 3 |
| Short night | 4, and the bathroom was played |
| Attic | 5 |
| Garden | 8 |
| Cellar | 10, and the ending was seen (`docs/second-half.md`) |

**A promise is an offer.** It is about the maze or the toys, is chosen before a run in a room that was won, and is
paid in advance: two bricks, 60 coins and a sticker at the start. The run is the same, the promise is not: *the way never has
more than 30 steps*. It is looked at when a wave starts, never in between, so the worm and the room cannot break it. The
HUD shows how it stands while building, the rug has it in chalk, and the start button warns once before a wave that would
break it. A broken promise is only that: the run goes on. (In the code and in saves it is called a deed.)

| Room | Promises |
| --- | --- |
| Bedroom | the way never longer than 30 steps; at most twelve toys; no two bricks touch |
| Kitchen | no way touches a belt from wave 6 on; the side in front of the pantry stays free; the edge of the rug stays free |
| Bathroom | no second upgrade; at most two toys of a kind; the side beside the tub stays free |
| Attic | no tin soldier; at most four kinds of toys; the end under the skylight stays free |
| Garden | the places around the wagon stay free; the terrace stays free; the patch beside it stays free |
| Cellar | no toy stands under water when a wave starts; no water pistol and no frog, the two toys that work under water; no brick is ever lifted |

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

**What opens is spread out.** First win: kitchen and a toy. Second win: keepsakes and the ladder. Third win: the endless run.
Bathroom: the short night. Garden: the long one.

**The short night** is the long one for beginners: bedroom, kitchen, bathroom, six waves each, two toys in the
suitcase, the boss at the end. It teaches the best late mode before the ending and has no harder nights after it.

**After the ending** the card never offers the same thing twice in a row: a box after every other run and after every
run that brought nothing new, a long night after every seventh, a whim of the house in every second run ([late-game.md](late-game.md)), in turn
with the first evening of a late bug, and between them the ladder, with a promise every third time. A step of
the ladder is won once for the whole house, so nobody climbs step 3 five times; the climb goes to the room that is the
farthest behind, and a lost one is offered one step lower. A promise that broke waits until four others had their turn.

**The road reads the player** (`Falls`, `SoftCatalog`, 0.26.0). Goals are counted by kind: new room, step, promise, long night, short
night. Two of a kind lost, and the next one of that kind comes milder: two hearts more, weaker bugs (55% of their
health, then 42 and 34%), the first three gifts of the parcel, a night has two rooms, a step is lower anyway. The card says so before the run, and it counts like the usual one. A win halves
the count, so who needed help gets it back after one more loss. Two of a kind lost in a row, and something else comes first.
Only the goal on the card is milder: who picks a step alone gets the step as it is, and who turned the parcel off gets no
help at all.

**The second start is another one.** Whoever lost the first run in a room meets bugs from next door in three of the waves 2 to
6 (`Evening.SECOND_START`), beside the new toy and the first gift of the parcel. The tip about the flick comes twice and
never again, the word that the room will move only in the first run of a room.

**A lost run without anything new** is followed by the offer of a box, before the ending too (`NextStep`, since 0.24.0): that is
where the longest stretches came from.

**A box on the way.** One puzzle box belongs to every door and teaches the rule behind it before the player pays for
not knowing it: the belts (Treadmill), the pipe (Pipe dream), two holes around the box (Round the box), the wagon (Two
addresses). It opens with its door, whatever else was solved, and the results offer it.

**A golden window** shines for step 5, for all three promises of its room, or for 80 waves held there, won or lost: four wins or
about seven evenings. The card of the room counts them. So nobody is shut out of the golden house, and most will mix.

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

Deeds (`tools\deeds.cmd`, 16 runs each, the building bot, waves 10, 14 and 18 together), all eighteen measured again for 0.29.0.

| Deed | Kept | Won | Kept by chance | Won without it | Way shared with the usual run | Two usual runs share |
| --- | --- | --- | --- | --- | --- | --- |
| short_way | 88% | 88% | 0% | 94% | 42% | 40% |
| handful | 100% | 75% | 0% | 94% | 41% | 40% |
| islands | 69% | 56% | 0% | 94% | 42% | 40% |
| dry_feet | 100% | 88% | 0% | 75% | 36% | 48% |
| pantry | 100% | 81% | 0% | 75% | 43% | 48% |
| clean_edge | 88% | 63% | 0% | 75% | 40% | 48% |
| half_wound | 100% | 56% | 6% | 31% | 43% | 40% |
| two_each | 100% | 75% | 0% | 31% | 40% | 40% |
| tub | 88% | 75% | 0% | 31% | 44% | 40% |
| off_duty | 100% | 63% | 0% | 63% | 38% | 37% |
| four_kinds | 100% | 75% | 0% | 63% | 41% | 37% |
| half | 100% | 81% | 0% | 63% | 40% | 37% |
| parking | 94% | 75% | 0% | 69% | 36% | 34% |
| terrace | 100% | 88% | 0% | 69% | 36% | 34% |
| patch | 94% | 75% | 0% | 69% | 35% | 34% |
| dry_guns | 75% | 56% | 6% | 69% | 51% | 47% |
| landlubbers | 100% | 75% | 0% | 69% | 49% | 47% |
| hands_off | 100% | 88% | 6% | 69% | 48% | 47% |

`landlubbers` took the place of `waders` in 0.29.0: 44% of the usual runs kept that one by chance, and with more steps it was
hardly winnable (12 steps: kept 19%, won 6%). Three promises are kept by chance in one of 16 runs, all others never.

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

**0.26.0**: a promise won in less than 40% was repaired or went. The edge of `clean_edge` is one cell wide instead of two,
`patch` and `half` are smaller, `scales` (19% even with six steps of tolerance) made room for `off_duty`, no tin soldier, and
every promise is paid in advance. 16 runs each, `mazer`, cards and kit:

| Promise | Kept | Won | Won without it | Way shared | Toys shared |
| --- | --- | --- | --- | --- | --- |
| short_way | 100% | 69% | 81% | 38% | 62% |
| handful | 100% | 69% | 81% | 42% | 33% |
| islands | 81% | 69% | 81% | 41% | 58% |
| dry_feet | 94% | 88% | 75% | 37% | 59% |
| pantry | 100% | 69% | 75% | 44% | 53% |
| clean_edge | 94% | 44% | 75% | 41% | 48% |
| half_wound | 100% | 63% | 56% | 41% | 8% |
| two_each | 100% | 50% | 56% | 41% | 24% |
| tub | 88% | 56% | 56% | 42% | 51% |
| off_duty | 100% | 75% | 50% | 39% | 35% |
| four_kinds | 100% | 56% | 31% | 40% | 42% |
| half | 100% | 75% | 31% | 39% | 53% |
| parking | 94% | 63% | 44% | 39% | 56% |
| terrace | 100% | 88% | 44% | 38% | 54% |
| patch | 88% | 56% | 44% | 36% | 49% |

The way (`tools\road.cmd`, the building bot follows the big card, wins and losses as they fall): eight players reach
the ending after 10 or 11 runs, one after 12, in about four hours, with all fourteen toys, never more than twice in a
row in one room. The same walk through the real menus (`tools\autoplay.cmd 1920x1080 story`) took ten runs.

**0.29.0**, the same six players each, with the next tide marked on the floor, `landlubbers` and the stranger in the long night. The
yardstick changed twice: the novice bot reads the marks for the next tide, and somebody met for the first time inside a
night counts from that minute on, not from the end of the night.

| After the ending | Novices, 0.27.0 | Novices | Good bots, 0.27.0 | Good bots |
| --- | --- | --- | --- | --- |
| The cellar | 6/10 | 6/10 | 6/6 | 6/6 |
| Steps | 16/38 | 17/39 | 21/34 | 20/33 |
| Promises | 8/26 | 8/26 | 14/17 | 14/17 |
| Long nights | 4/19 | 2/19 | 8/17 | 9/17 |
| All goals after the ending | 37% | 35% | 66% | 67% |
| Longest stretch without anything new, minutes | 24 to 38 | 24 to 33 | 29 to 42 | 23 to 42 |

One of six novices and three of six good bots still wait longer than 30 minutes once. **What is left after hour eight**: nobody
new. All bugs, guests and second bosses have come by then, so a night in the ninth hour has no stranger. What remains is
steps, promises, nights, golden windows and the sticker sheets: goals, but no first times.

**0.27.0**, six players each, ten hours, with the cellar, the late bugs and guests and the second bosses. The novice bot sees the
chalk line of the water now, as everybody can; nothing else about the bots changed.

| After the ending | Novices, 0.26.0 | Novices | Good bots, 0.26.0 | Good bots |
| --- | --- | --- | --- | --- |
| The cellar | | 6/10 | | 6/6 |
| Steps | 19/43 | 16/38 | 19/39 | 21/34 |
| Promises | 10/27 | 8/26 | 13/16 | 14/17 |
| Long nights | 4/20 | 4/19 | 10/19 | 8/17 |
| All goals after the ending | 37% | 37% | 57% | 66% |
| Longest stretch without anything new, minutes | 27 to 43 | 24 to 38 | 34 to 43 | 29 to 42 |

The 30 minutes are not reached: two of six novices and five of six good bots wait longer once or twice. A long night that is held takes 33
minutes at one sitting, and after hour eight all late things have come. More of the same would only stretch it; what is
missing is something new inside a long night and something for the ninth hour.

**0.26.0**, six players each, ten hours (`tools\road.cmd 6 hours-10 each novice`, the same without `novice`). Goals reached of those
tried, before and after the ending:

| | Novices, 0.25.0 | Novices | Good bots, 0.25.0 | Good bots |
| --- | --- | --- | --- | --- |
| New rooms before | 30/58 | 30/60 | 30/34 | 30/33 |
| Steps after | 3/34 | 19/43 | 12/27 | 19/39 |
| Promises after | 2/38 | 10/27 | 17/34 | 13/16 |
| Long nights after | 2/19 | 4/20 | 10/18 | 10/19 |
| All goals after the ending | 7% | 37% | 46% | 57% |

Nobody loses the same kind of goal in more than two runs in a row, because something else comes in between. Counted by kind
alone the milder form is still lost now and then: three of a kind before a win is the most that happened. The novice bot
reads promises about toys since 0.26.0; before, it broke them without knowing, so its old share is a little too low.
The longest stretch without anything new was 27 to 43 minutes for novices and 34 to 43 for good bots, nearly always after the ending: rules
cannot mend that, only things nobody has seen yet.

**0.24.0**, eight novice bots that lose more often: the ending after 12 to 22 runs, the middle 16. The longest stretch without
anything new was 26, 30, 28, 27, 29, 23, 24 and 25 minutes, so nobody waits over 30. Before the box after a dry run two of
the eight waited 46 and 51.

Up to 0.23.0, good bots: a stretch without anything new (a toy, a door, a sheet, a deed or a step met for the first time, a new bug or card, a
box) stays under 30 minutes up to the ending, in one of eight it was 31. After it four players had one of 33 to 40
minutes, up to hour eight: the first long night, which is one sitting. Before the
rules after the ending above such stretches lasted 60 to 108 minutes.
