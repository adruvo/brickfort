class_name BugCounsel
extends RefCounted
## What helps against a bug, as the player reads it on the note of the wave: one short line about
## its trick and the toys that answer it. Follows from the rules (who flies, who is armored, who
## cannot be slowed), it is advice and changes nothing.

## Toys shown for one bug at most.
const SHOWN: int = 3


## The toys that answer this bug, only from those the run may use.
static func toys(kind: int, setup: RunSetup) -> Array[int]:
	var result: Array[int] = []
	for toy: int in ToyFacts.ANSWERS.get(kind, []):
		if setup.allows_toy(toy) and result.size() < SHOWN:
			result.append(toy)
	return result


## A few words about the trick of the bug.
static func trait_key(kind: int) -> String:
	return "BUG_%s_SHORT" % EnemyCatalog.IDS[kind].to_upper()
