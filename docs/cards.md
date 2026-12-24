# Tonight's cards

What comes in a run is dealt, not listed, so no two runs are the same and the player has a say in it. This replaces
the dares.

- **Waves 1 to 6** are the lessons of the room. They stay as they are until the room was won once; after that some
  of them come from the room next door.
- **Waves 7 to 19** are dealt by the seed.
- **Before waves 8, 11, 14 and 17** two cards lie on the table. The player picks one, and only then builds.
- **Wave 10 or 13** brings a guest. Wave 20 is the boss, as before.

## A card is a record

`CardCatalog` (src/data/card_catalog.gd) holds one row per card, `WaveCard` is one that was dealt:

| Field | Meaning |
|---|---|
| `card` | `CardCatalog.Card`. The order is save format: append only |
| `room`, `row` | The crowd that comes with it: a row of `WaveTable` (own room or the one next door) |
| `hard` | One of the two cards of a choice: twice the health, twice the gift |
| `gift`, `many` | Coins, bricks or hearts, and how many |

**The hand** (`Evening`, src/sim/evening.gd) follows from the seed, the room and the step alone, with a random
stream of its own. So everybody has the same cards in a daily or weekly run, and nothing of the hand has to be
saved but what was picked. An empty `Evening` (puzzle boxes, tests, runs saved by an older version) is the table as
it stands.

**The deal.** The 13 rows of waves 7 to 19 of the room and four of the room next door are the crowds. No crowd comes
twice in a run and no special card is offered twice. The two cards of a choice never have the same gift. Lights out
and the lamp moth are never in one run. Of the four choices two are between two special cards and two between a
special card and another crowd, so a run offers six of the eight. From step 8 on, where a boss visits wave 10, the guest always comes in 13.

**The budget.** Every kind of bug has a weight (`EnemyCatalog.threat`: health, armor, shell, pace, flight; `WaveTable.weight` adds up a wave). The weight of
today's row for a wave is its budget. A dealt crowd gets as many bugs as the budget pays for, times the share of its
card, and the bugs get the health of their card (`CardCatalog.HEALTH`, the number to tune). The health curve, the coins and the ladder rules stay where they are.

**A room that was never won** is dealt more gently, because a new player still learns the toys. The dealt waves have
75% of that health (`Evening.NEW_ROOM`), and there is one hard card in the whole run, before wave 14 or 17
(`Evening.FIRST_HARD`). All other tables have two plain cards that differ in who comes and in the gift. A room that was
won once is dealt in full.

**The plainer card always lies first** and has the focus, for everybody: nobody gets a hard wave by pressing the button
once too often.

**The gift** is paid after the wave when nobody got into the toy box. Else it is gone, and nothing more is lost.

**Other modes.** Long night: one choice in every room, before its fifth wave (the budget of the wave it stands for).
Endless: before every fourth wave the wave as it is, without a gift, lies beside one special card with a gift; who
always leaves the card plays the run of before. Daily and weekly: dealt from the seed of the day, never from what
the profile has won. Puzzle boxes: none. With the skeleton key every gift is twice as big, but a wave that had none to
give costs 12 coins.

## The eight special cards

| Card | Rule | What the player does | Answers | Gift |
|---|---|---|---|---|
| **The parade** | Ants march behind a drummer. While the drum beats they take half the damage. A flick makes him drop the sticks for 4 s; when he falls all ants stop for 2 s | Reach into the column instead of its head, save flicks for him | Plane, robot, marble | Coins |
| **The thief** | Three thieves leave the way, pull a stud out of a brick and carry it back to the hole they came from. Popped on the way out, the stud flies back. Without a stud on the rug they go for the box | Guard the way out too, not only the way in | Water, clay, train | Coins |
| **Moving day** | Every beetle carries a brick. Popped inside a chalk ring, the brick is yours, three at most | Bend the way through a ring and fight there | Robot, top, train | The bricks |
| **Night moths** | Each one flies to the strongest toy that is still awake and sits on it: the toy sleeps until the moth is shot or flicked | Spread the strength, cover toys with toys | Plane, frog, soldier | Hearts |
| **The queue** | Snails in front, roaches behind, nobody overtakes | Hit the whole block at once, be ready when the last snail is gone | Marble, robot, paint | Coins |
| **Two doors** | The wave comes out of both holes at the same moment, half and half. The player may shut one of them: then all come out of the other, for half the gift | Compare the two ways, and pay with the gift when one of them is too short | Marble, train, drum | Hearts |
| **The tunnel** | A mole cricket digs between two marked cells of the way. The short cut is open until the cricket is popped | Kill it before the first mark, or wait at the second | Robot, frog, surprise box | Bricks |
| **Lights out** | Toys reach 2 cells. In the light of three torches they see as always | Build in the light | Top, clay, water | Coins |

## The guests

A guest walks with a smaller crowd and has the health of a small boss. It takes 4 toys if it gets in and pays 60
coins if it does not.

| Guest | Rule | What the player does |
|---|---|---|
| **The locksmith** | The second hole is locked. It walks around the edge of the rug to the lock and works there for 4 s. From then on every second bug comes out there | Guard the edge between the holes |
| **The weaver** | Steps over the bricks straight to the box and pulls a thread. While she lives, all others walk along the thread behind her: the maze does not count. When she falls the thread tears and everybody drops to the floor | Strength in the middle, not along the way |
| **The twins** | One out of each hole. When one falls, the other brings it back after 5 s with half the health, three times at most | Let them meet and take them down together |
| **The lamp moth** | One half of the room is dark: toys there reach 2 cells. After 8 s it flies to the other half | Do not keep everything in one half, reach high |

## How a player sees it coming

The choice is a page with two cards: the picture, the name, the rule in one sentence, the bugs with their numbers and
the gift; the hard card has a red line and says that it is twice as tough. The page can be pushed aside to look at the
room, and until a card is picked nothing is told about the wave. A guest is named one wave ahead. In the build phase everything a card needs stands on the rug
already: the rings, the two ends of the tunnel (they follow the way while the player builds), the light of the
torches, the lock on the hole. The note of the wave has a tile for every special bug, like for any other.

## Changed against the audit

- **The parade.** Scattering over all ways would help the player: in a maze every other way is longer. Now the
  drummer protects his ants, which makes him a target.
- **The weaver.** A closed passage makes the way longer too, or there is no other way and she can close nothing. Now
  she goes over the walls.
- **The carrier is cut.** A bug that takes a brick out of a wall is the woodworm of pass 1, and a bug with a brick on
  its back is moving day.
- **Every choice has a hard card** once the room was won. With fixed gifts one card would always be the better one. So either card can be
  the hard one, and the same card is worth it in one run and not in the next.
- **Lights out and the lamp moth** ask for nearly the same, so a run has one of them at most. Night moths come to a
  small rug in smaller number (one for every three toys), or they would put everything to sleep.
- **Two doors** was only a wave with more bugs on step 3 and above, where both holes are open anyway. Now it is the one
  wave in which a hole can be shut. A button beside the start button turns through both open, the first shut and the
  second shut; a padlock hangs before the hole, and the ways and the numbers over the holes follow at once. It can be
  changed until the wave starts and is in the saved run (`TdCards.shut()`).

## Measured

`tools\balance.cmd 32 rooms cards` (`judge`, `greedy`, `timid`, `step-N`), 2026-12-24, `mazer` and `focus` in all five
rooms, runs won. A coin decides for the BLIND bot. The JUDGE plays the wave with both cards on a copy of the run and
takes the better end, which is more than any player can do.

| | Step 0 | Step 3 | Step 6 | Step 10 |
| --- | --- | --- | --- | --- |
| The table before (0.18.0) | 87% | 61% | 24% | 5% |
| A coin decides | 83% | 57% | 15% | 4% |
| Always the easy card | | 68% | | |
| Always the hard card | 78% | 48% | | |
| The judge | | 73% | | |

- **A new player** (`64 novice free rooms learning cards`, a room that was never won): 38% by coin and 46% with the easy
  card, 34% without cards. Before the one late hard card it was 19% by coin.
- **Two runs of a room** share 8% of the waves 7 to 19 in the same place and 41% anywhere, 10 of 13 at the very most.
- **Taken by the judge** on step 3: every card in 43% to 63% of the tables it lay on, the hard side in 67%, a little
  more than the 65% that were wanted. With two doors it shuts a hole in 16% of the waves: sometimes right, mostly not.
- **The guests** on step 6, the same runs with each of them in turn (`guest-ID`, 880 runs, 780 for the weaver): who
  meets the weaver wins 23%, the locksmith 22%, the lamp moth 25%, the twins 26%.
- **The bathroom** is the room where a wrong card costs most. `mazer` on step 0, 96 runs: 96% without cards, 94% with
  the easy card and with the judge, 83% by coin, 72% with the hard card. Nearly nothing is lost in dealt crowds and
  plain cards; a hard special card taken blind costs 1.5 hearts, and six of the sixteen lost runs ended in one. That is
  the bet, so it stays.
- **Known weakness:** the easy card is a good answer nearly always, only 5 points behind the judge on step 3. The hard
  one pays for somebody who sees that the maze fits it.

## Shared with the maze that moves (pass 1)

Bricks that are lifted or gnawed, the ball, the plug and the trapdoor belong to pass 1. The names both sides use:

| Name | What it does | Written by |
|---|---|---|
| `TdSim.floor_changed()` | The floor is not what it was, in a wave or between two: the ways of trains, bugs whose next cell is a brick now, toys. Call it after every change of `TdGrid` in a wave | cards |
| `TdGrid.is_floor(cell)` | Can a bug stand here: no brick, no ball | cards, pass 1 adds the ball |
| `TdGrid.tunnel_open(a, b)`, `tunnel_shut()` | A second short cut beside the pipe. `set_pipe()` for the plug only between two waves | cards |
| `TdEvents.Kind.BRICK_GONE` | A brick left the rug: a = `TdSim.Gone` (LIFTED, GNAWED), b c = cell, d = color | pass 1 |
| `TdEvents.Kind.BRICK_BACK` | It is on the rug again: b c = cell, d = color | pass 1 |
| `TdCards.act` | The rule of the card that is played (`TdAct`), a wave long. It asks `floor_changed()` like everybody else | cards |
| `TdEnemies.loads.bricks` | Bricks the player gets in the next build phase; moving day adds to it, a gnawed one may too | both |

What the cards promise: they read `grid.entries`, `grid.goal`, `grid.stud` and `grid.brick` in the moment they need
them and never keep a cell from one wave to the next. A thief whose brick is gone looks for another stud. New kinds
of bugs and events go to the end of their lists: who lands second moves behind the other.

### Where the moving maze meets the cards when it is rebased on 0.20.0

Compared with branch `next/maze` at eff4ef4, 27 files are changed on both sides. What needs a decision:

| File | What the cards did | What the maze has to do |
|---|---|---|
| `src/data/enemy_catalog.gd` | `Kind` 22 to 29 are DRUMMER to LAMP_MOTH, `COUNT` is 30 | WOODWORM becomes 30, `COUNT` 31; its value goes to the end of every table with one row per kind. `is_single(kind)` names the bugs that are never champions and carry nothing: add it there |
| `src/game/enemy_models.gd`, `src/game/enemy_layer.gd`, `src/data/bug_counsel.gd` | Meshes, sizes, colors and words of the eight bugs; `MESH_KINDS` is the list of kinds with a mesh | The worm goes behind them, `BARE_SNAIL` and `ROLLED` move on by one |
| `src/sim/td_events.gd` | DRUM to LAMP at the end | GNAW, BRICK_GONE, BRICK_BACK, FLOOR_MOVED behind LAMP |
| `src/sim/td_grid.gd` | `is_floor`, `field_to`, `floor_near`, `tunnel`, `tunnel_open`, `tunnel_shut` | Keep one `is_floor` and one `floor_near`, those of the maze (they know the ball); `field_to` has to flood `wall` instead of `brick` |
| `src/sim/td_sim.gd` | `cards` instead of `dares`; `floor_changed()`; nothing can be built or taken back while `cards.is_choosing(self)`; `cards.act.lay(self)` after a brick was laid or taken back | Keep one `floor_changed()`. A lift, a brick laid again and `TdUndo` ask `is_choosing` too and end with `cards.act.lay(self)`, or rings and tunnel stand on the old way |
| `src/sim/spawn_queue.gd`, `src/game/ui/wave_strip.gd` | `left_by_kind()` | The same function is in both: keep one |
| `src/sim/wave_plan.gd`, `src/sim/night_plan.gd` | `groups()` is `_groups()` with the card on top; the row of a wave comes from `_row()`, which the long night overrides | `TdMoves.worm_groups()` goes on top of `_groups()`, `table_wave()` stays beside `_row()`. Worms are not in the budget of a card |
| `src/sim/td_combat.gd` | `dark`: reach of toys without light | Nothing, `carry()` stands beside it. `refresh()` after a ride brings the reach up to date |
| `src/sim/td_bot.gd` | `cards: TdBotCards`, asked first in the build phase | `maze.lift()` comes after the card was picked |
| `src/sim/run_save.gd` | Key `cards`, `dares` is not read any more | Its key `moving` stands beside it |
| `src/game/game.gd`, `src/game/room_view.gd` | `is_choosing()`, `EveningPlay`, `CardLayer` | `MoveNews.after_wave` before the page with the cards opens; `MoveLayer` and `CardLayer` are both bound |
| `src/game/ui/game_hud.gd` | No `dare`; `HoleButton` stands beside the start button | Hide it with `asking` like the start button |
| `src/game/build_tips.gd` | Tips of cards come first | Then those of `MoveNews` |
| `tools/balance.gd`, `tools/autoplay.gd` | Options `cards`, `table`, `judge`, `greedy`, `timid`, `novice`, `learning`, `guest-ID`; scenarios `evening`, `acts`, `cardpages` | Both lists stay |

`DareCatalog`, `TdDares`, `DareCard` and their tests are gone; whatever still says `sim.dares` or `plan.dare` in a new
file asks `sim.cards` or `plan.evening`. `locale/strings.csv`, `game_colors.gd`, `toy_room_sounds.gd` and the documents
only have lines of both sides next to each other. After the merge measure the woodworm in a wave of the tunnel and of
moving day, those two change the way in the wave as well.
