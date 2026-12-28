# Bosses that ask something (0.30.0)

A boss is the peak of a room. Until 0.29.0 most of them were a thick bar: the only answer was a good
floor, and that was given before the wave. Now every boss asks something **during** the fight.

## One language for all of them

1. **The moment.** The boss stops, rears up and a golden ring closes around it (1.6 seconds).
2. **The answer.** A flick into the ring. The right answer costs nothing and always works, also when all three flicks went at
   ants. Only a piece of a tail costs one.
3. **What is seen.** The boss falls on its back and kicks with its legs for three seconds. It does not do its thing, does not walk
   and every hit counts three times ("x3").
4. **Who misses it** gets the stomp, the ants, the charge, as always, and the boss makes up for the 1.6 seconds it stood.

A toy that holds the boss in its moment (drum, box, clay and the like) keeps it there longer and gives the finger more time; it ends a charge that
has begun, but turns nobody over. A puzzle box has no hand: there the bosses are as they were.

## The eleven

| Boss | What it does | What the player does during the fight | What is seen when it works |
|---|---|---|---|
| Ant queen | stops every 6 s and lays two ants | flicks her before she lays | no ants, she lies on her back |
| Roach king | rears up every 6 s and stamps, toys within 2.3 cells fall over for 3 s | flicks him while he is up | no stomp, he lies on his back, the toys go on |
| Centipede | six tail pieces protect the head; it rears up every 7 s and runs for 2 s | tears pieces off with flicks (each costs one, and a loose piece runs), or flicks the head while it is up | the piece comes loose, with the last one the head turns over; or it lies on its back, tail or not |
| Stag beetle | lowers its horns every 7 s and charges at three times the pace | flicks it while it aims or runs, or holds it | the charge ends on its back |
| Dung beetle | throws dung at the closest toy every 7 s, which is silent for 3.5 s; below 70 and 40% health he kicks the wagon one place on instead | flicks him while he aims, or lets the wagon roll because the new way is longer | nothing flies and nothing rolls, he lies on his back |
| Bed bug | drinks from the closest toy every 7 s, which sleeps for 5 s; splits in two at half its health | flicks it before it drinks; with two of them, which one first? | the toy stays awake, the bug is on its back |
| Blowfly | flies over the maze, sits for 3.4 s | flicks it while it sits, where every toy reaches it | it lies on its back for three seconds, and then flies on |
| Giant pill bug | rolls every 7 s, fast and nearly safe | flicks the ball | the ball tips over and lies open |
| House longhorn | breathes in every 7 s, then creaks and all others run | flicks it before it creaks | silence, it is on its back |
| Mole cricket | digs three cells on every 8 s, six cells below 75, 50 and 25% of its health | flicks it before it is gone | it stays where it is, on its back |
| Diving beetle | hardly feels a hit in the water; comes up for air every 6 s | flicks it while it breathes | it floats on its back, open |

The tray says the answer beside the health of the boss for the whole fight, the first meeting says it in one sentence, and
the page after a lost run says how many moments were missed ("The roach king stamped 9 times. Flick him while he rears up.").

## Where it is

`TdMoments` (sim) holds who gathers itself and who is on its back; `TdHabits.turn()` asks it before a boss does its thing,
`TdFlick` and `TdEnemies.stun()` give the answers. `BossTilt` is the pose, `FlickHand` draws the ring, `FlickAim` prefers a boss in its
moment to the ants around it, `RunReview` names the reason.

## Measured

`tools/bosses.gd -- 4`: the building bot, four fights with every boss, by the clock of the game at 1x. "Quiet" is the longest
stretch in which no bug falls and nothing can be decided; a moment that can be answered is a decision. Without a hand the moments pass.

| Boss | Seconds, no hand | Quiet | Seconds, with a hand | Quiet | Moments |
|---|---|---|---|---|---|
| queen | 125 | 7.1 | 138 | 10.6 | 14 |
| bedbug | 130 | 10.4 | 127 | 11.6 | 15 |
| roach_king | 136 | 8.1 | 108 | 10.5 | 11 |
| blowfly | 75 | 4.2 | 52 | 6.2 | 8 |
| centipede | 102 | 8.0 | 81 | 11.2 | 14 |
| isopod | 99 | 6.9 | 86 | 10.8 | 8 |
| stag | 99 | 9.5 | 113 | 11.6 | 10 |
| longhorn | 113 | 9.7 | 108 | 11.6 | 10 |
| dung_beetle | 112 | 7.4 | 82 | 7.4 | 13 |
| mole_cricket | 74 | 8.3 | 71 | 8.3 | 11 |
| diver | 108 | 8.4 | 112 | 10.3 | 12 |

No fight has a quiet stretch over 12 seconds, with or without a hand. With a hand
2 of 44 bosses reached the toy box, without one 24. Eight fights are shorter with a hand (2 to 31%), those with the queen, the stag beetle
and the diving beetle 4 to 14% longer. Four fights each say no more than that.

Three mistakes were found by measuring: a boss that stands still for 1.6 seconds was an easier boss for
everybody, so the kitchen fell too often on step 10 (now it makes up for the time); with all flicks thrown at ants nobody could
answer (now an answer to a boss always works), and a quick finger could hold the blowfly on the floor for good (now it flies on after its
three seconds).
