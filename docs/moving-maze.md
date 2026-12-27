# The maze has to move

Until 0.19.0 a brick lay for the whole run. From wave 10 on the only question was where the next brick goes. Now three
things question the maze: the player's own hand, a bug that eats walls, and the room itself.

One rule holds for all of it: **a brick never disappears. It comes back into the hand, with the toys that stood on
it.** So everything here is a disturbance and never a ruin.

## Lift and lay again

From wave 4 on the player picks up a brick that lies, carries it, turns it and lays it somewhere else.

- **The first one in every build phase is free**, then 25, 50, 75 coins and so on. When the room moved (below, and the
  wagon of the garden), the first **three** are free: the room broke the plan, so repairing it is play and not a fine.
- **The toys ride along** on their studs, with everything they learned. Nothing has to be bought or placed twice.
- **It is only paid when it lies somewhere new.** Until then the brick is still in its old place for the rules. So a
  save in the middle, a pause or a slip of the thumb cannot lose anything. Laid back where it was costs nothing.
- **The way must stay open**, as for a new brick.
- **Undo** takes the last act back, a new brick or a lifted one, with its coins.

The gesture, by device:

| | Pick up | Turn | Lay | Put back |
|---|---|---|---|---|
| Mouse | Press the brick and drag, or click it | Right button, also while dragging | Let go, or click Place | Escape |
| Touch | Press the brick and drag, or tap it | Second finger, or tap the floating brick | Let go, or Place | Cancel |
| Pad, keys | Rug cursor on the brick, A | X | A | B |

A dragged brick lies where it is let go: no button to confirm, Undo is there. A tap on a toy still opens the toy,
because that is what the thumb learned first; the brick under it is carried off by dragging, or with X when the toy is
open. While it is in the hand the old place stays marked and the blue way shows how the bugs would walk.

## The woodworm

A larva that lives in wood and hates detours. In every room from wave 12, then every third wave:
12, 15, 18, so never in a wave of a normal run that has two cards on the table or a guest ([cards.md](cards.md)).
Two of them in wave 18.

- It looks for **the brick that costs it the most steps**: how much shorter would my way be without this one? If none
  saves 8 steps, it is a bug like any other.
- It walks its way up to that brick, stops and **gnaws for 7 seconds**. Then the brick falls out of the wall and the way
  is short for everybody until the wave is over. The next build phase begins with that brick in the hand.
- **The build phase shows its choice**: tooth marks and sawdust on the brick, and the worm knocks in it now and then.
  The marks jump to another brick while the player builds, so the maze can be tested against it.
- What helps: toys around the marked place, a wall two bricks thick (no single brick saves anything then), a flick or a
  push, which makes it start anew, lifting the marked brick away, or a bait: a worthless detour in front of the best
  guns.

## One thing that moves in every quiet room

Kitchen (belts turn) and garden (the wagon rolls) have theirs. The other three get one each. **The build phase before it
shows it**: an outline on the rug, the bricks that will be hit rattle, and an orange way for the time after.

| Room | What | After waves |
|---|---|---|
| Bedroom | **The beach ball** rolls onto 2 x 2 cells, lies there, and later rolls on | 6, 11, 15 |
| Bathroom | **The plug**: the far end of the pipe closes and another drain opens | 5, 11, 15, 18 |
| Attic | **The trapdoor**: one of the two holes closes and one at another edge opens | 9, 15 |

What stands on the outline comes into the hand. If that closed the last way, one more brick next to it falls out, and
it rattles before as well: **the way never closes, and nothing is refused because of something that comes later.** The
places follow from the seed and the wave alone, like the belts. Nothing about them is saved.

**In a room that was never won** all of this comes slower: the room moves once, after wave 11 (attic: 15), and there is
one worm in wave 12 and one in wave 18. Somebody who still learns the toys has enough to do.

In endless runs the ball and the plug go on every 5 waves after wave 15, the trapdoor every 7, and the first worm comes
in wave 13. In a normal run no room
moves right before a choice of cards.

## Thought through

- **Somebody who only lifts** repairs the maze for free once a wave. That is meant: it is the reason to look at the
  whole rug again. Against the perfect snake stands the worm: the longer the detour behind one brick, the surer it is
  the marked one. The health of the late waves was raised by what lifting is worth to a careful bot.
- **Somebody who never lifts** still gets every brick back and can lay it anew. They lose the free correction and the
  toys that stand at a way nobody takes any more.
- **A toy on a gnawed brick** is out for the rest of the wave and comes back on its brick. If the brick is not laid
  again, the toy is paid back in full.
- **Undo** never crosses a wave. A brick that came back can be undone like a new one.
- **Saves** hold which cells belong to one brick, the lifts of this phase and the bricks in the hand. Runs saved before
  0.21.0 are played to their end without any of this: their rug may already stand where the ball wants to lie.
- **Daily and weekly runs**: places and waves follow from the seed, so they are the same for everybody.
- **Long night**: six waves in a room. Lifting from the first brick on, one move of the room after wave 3, worms by the
  wave of the normal run that is played.
- **Puzzle boxes**: nothing moves. Their answer is a still picture.
- **The thumb on a phone**: the brick floats above the finger like a new one, the drop is on letting go, and the turn is
  a tap anywhere with the other thumb.

## Changed against the audit

- The toys ride on the brick instead of going back to the hand: one press less for each of them.
- The worm wants 8 steps and not 12, and shows its mark all the time while building.
- The trapdoor and the plug push bricks out like the ball does: one rule for three rooms.

- Three free lifts after a move of the room, not in the audit: without them a careful bot lost more by the trapdoor
  than it could repair, and repairing it was a fine.
- The first worm of every room comes in wave 12 and not in 11 in the bedroom: wave 11 has two cards on the table.
- The bathroom has a fourth drain and moves once more after wave 18 (0.22.0): it changed little after wave 15. A run
  saved before keeps its three drains.
- The first worm of an endless run comes in wave 13 (0.22.0): with it in wave 12, already the heaviest of the first
  ones, runs ended 0.8 waves earlier.
- Slower in a room that was never won, for the same reason as the cards.
- From step 3 on the bugs got 5 to 7% more health than before, because lifting is worth more there than anything the
  room does (`LadderCatalog.HP`).

## Measured

2026-12-24, 24 runs per cell, all toys, cards by coin, `mazer` unless something else stands there. `still` is the same
version with a maze that does not move. Runs won, bedroom, kitchen, bathroom, attic, garden:

| Step 3 | Won |
| --- | --- |
| Lifts as well as it can | 67, 54, 63, 54, 58% |
| Never lifts | 33, 25, 42, 33, 38% |
| Lifts at random | 0, 13, 0, 13, 0% |
| Does not look at the marks of the worm | 54, 46, 50, 50, 46% |
| `still` | 63, 58, 71, 58, 38% |

- **The way** (cells of the shortest way in wave 20 that were not on it in wave 10): 51, 39, 60, 45, 51%.
- **Other steps**: step 0 wins 100, 83, 75, 83, 100%, step 6 21, 21, 8, 21, 21%, step 10 4, 4, 4, 4, 0%. `focus` on
  step 3: 63, 58, 58, 63, 17%, on step 0 88, 83, 88, 92, 54%.
- **A new player** in a room that was never won (`novice learning`): 46, 46, 17, 58, 50%, `still` 63, 54, 17, 67, 58%.
  The worm and the one move cost about 8 points.
- **Endless** runs of `mazer` end after 11.6 cleared waves, `still` after 12.4; with 0.22.0 after 12.5.
- **The first long night** is held by `mazer` in 9 of 12.
- **Nothing new for** 4.7 minutes at the longest ([testing.md](testing.md), Pace of the first run).

## Names shared with tonight's cards ([cards.md](cards.md))

Used as they stand there: `TdSim.floor_changed()`, `TdGrid.is_floor()`, `TdEvents.Kind.BRICK_GONE` and `BRICK_BACK`,
`TdSim.Gone`. New here: `TdSim.Gone.PUSHED` (the room did it), `TdGrid.piece` (which cells are one brick),
`TdGrid.wall` (bricks and the ball: what a flood must not enter), `TdSim.loose` (bricks in the hand that lay before,
with their toys) and `TdEvents.Kind.FLOOR_MOVED`. A card that wants to take a whole brick calls `LooseBrick.take()`.
Card waves do not carry the worm: it comes by itself, from `TdMoves.worms()`.
