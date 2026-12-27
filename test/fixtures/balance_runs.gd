class_name BalanceRuns
extends GdUnitTestSuite
## What the tests in test/balance/ share: whole seeded runs with TdBot, on several threads.

## Wins of few runs jump around; the ladder gets more of them, on several threads, and the steps
## that few win twice as many.
const LADDER_RUNS: int = 16
const HIGH_RUNS: int = 32
const THREADS: int = 4

var _sums: Array[Vector3i] = []
var _minutes: Array[float] = []
var _coins: Array[int] = []


## Plays careful runs with everything unlocked. x: wins, y: cleared waves, z: lives left.
func _play(room: int, rung: int, runs: int) -> Vector3i:
	_sums.clear()
	_sums.resize(runs)
	_minutes.resize(runs)
	_coins.resize(runs)
	var group: int = WorkerThreadPool.add_group_task(_run.bind(room, rung), runs, THREADS)
	WorkerThreadPool.wait_for_group_task_completion(group)
	var sum: Vector3i = Vector3i.ZERO
	for one: Vector3i in _sums:
		sum += one
	return sum


func _run(index: int, room: int, rung: int) -> void:
	var sim: TdSim = TdSim.new(1000 + index, RunSetup.everything(), room, rung)
	TdBot.new(77 + index, TdBot.Style.MAZER).run(sim)
	var won: int = 1 if sim.phase == TdSim.Phase.WON else 0
	_sums[index] = Vector3i(won, sim.waves_cleared, sim.lives)
	_minutes[index] = float(sim.ticks) / 1800.0
	_coins[index] = sim.coins_earned


## Every band of the ladder is harder than the one before.
func _check_ladder(room: int) -> void:
	var normal: Vector3i = _play(room, 0, LADDER_RUNS)
	var low: Vector3i = _play(room, 3, LADDER_RUNS)
	var middle: Vector3i = _play(room, 6, HIGH_RUNS)
	var top: Vector3i = _play(room, 10, HIGH_RUNS)
	# Steps 0 to 2 are for everyone, the top is for experts: the bot rarely gets there.
	assert_int(normal.x).is_greater_equal(10)
	assert_int(low.x).is_between(5, 15)
	assert_int(middle.x).is_between(2, 22)
	assert_int(top.x).is_less_equal(6)
	assert_int(low.z).is_less(normal.z)
	@warning_ignore("integer_division")
	assert_int(middle.y).is_less(normal.y * HIGH_RUNS / LADDER_RUNS)
	assert_int(top.y).is_less(middle.y)
