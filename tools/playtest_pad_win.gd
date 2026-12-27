class_name PlaytestPadWin
extends PlaytestGallery
## A whole run won with a gamepad only, from the menu to the results. A bot plans every build
## phase on a copy of the run (_PlanSim writes down what it does), the same is then done with the
## d-pad, A, B and X on the real one. After every phase the two must be equal.
##
##   tools\autoplay.cmd 1280x800 padwin

enum Did { BRICK, SKIP, BUY, UPGRADE, SELL, STICKER }

const PAD_WIN_SEED: int = 1007
const PAD_WIN_BOT: int = 84
## Waves of which a picture is taken.
const PAD_SHOTS: Array[int] = [1, 5, 10, 15, 20]


func _pad_win() -> void:
	await _wait(1.5)
	Save.data["unlocked"] = Array(MetaCatalog.ids())
	RunRequest.reset()
	RunRequest.forced_seed = PAD_WIN_SEED
	await _pad(JOY_BUTTON_DPAD_DOWN)
	await _pad(JOY_BUTTON_DPAD_UP)
	await _pad_to("Next")
	await _pad(JOY_BUTTON_A)
	await _wait(1.6)
	await _expect_scene("Game")
	var game: Game = _game()
	if game == null:
		return
	var sim: TdSim = game.sim
	var plan: _PlanSim = _PlanSim.new(sim.run_seed, sim.setup, sim.room, sim.rung)
	var bot: TdBot = TdBot.new(
		_winning_seed(sim.room, PAD_WIN_SEED, PAD_WIN_BOT), TdBot.Style.MAZER
	)
	while not sim.is_over() and not _failed:
		plan.did.clear()
		bot.play_build(plan)
		for deed: Array in plan.did:
			await _pad_deed(game, deed)
			if _failed:
				return
		var same: bool = JSON.stringify(sim.to_dict()) == JSON.stringify(plan.to_dict())
		_expect(same, "wave %d: the pad built what was planned" % sim.wave)
		var wave: int = sim.wave
		if wave == 2:
			await _pad_reads(game, "bug")
		if wave == 5:
			await _pad_reads(game, "sticker")
		if wave in PAD_SHOTS:
			await _shot("padwin_%02d_built" % wave)
		await _pad_to_control(game.hud.start_button)
		await _pad(JOY_BUTTON_A)
		_expect(sim.phase != TdSim.Phase.BUILD, "wave %d starts with the pad" % wave)
		plan.start_wave()
		while plan.phase == TdSim.Phase.WAVE:
			plan.step()
			plan.events.clear()
		if wave in PAD_SHOTS:
			await _wait(4.0)
			await _shot("padwin_%02d_wave" % wave)
		game.time_boost = 8
		await _until(func() -> bool: return sim.phase != TdSim.Phase.WAVE, 120.0)
		game.time_boost = 1
		await _wait(0.5)
		print("HANDS pad only: wave %d done, %d toys left in the box" % [wave, sim.lives])
	_expect(sim.phase == TdSim.Phase.WON, "the pad wins the run")
	await _shot("padwin_victory")
	await _until(func() -> bool: return game.results() != null, 10.0)
	await _wait(3.0)
	await _take_gift(true)
	_focus_kept("results of the win")
	await _shot("padwin_results")
	await _pad_to_control(game.results().menu_button())
	await _pad(JOY_BUTTON_A)
	await _wait(1.6)
	await _expect_scene("MainMenu")


## The pad walks onto a bug or a sticker, and the lane of the tray tells about it.
func _pad_reads(game: Game, kind: String) -> void:
	for node: Node in game.hud.strip.find_children("*", "Control", true, false):
		var control: Control = node as Control
		if not str(control.get_meta(&"tells", "")).begins_with(kind):
			continue
		var before: String = game.hud.board.news()
		await _pad_to_control(control)
		_expect(game.hud.board.news() != before, "the pad reads a %s" % kind)
		await _shot("padwin_reads_%s" % kind)
		return
	_fail("no %s to read in the tray" % kind)


func _pad_deed(game: Game, deed: Array) -> void:
	var what: int = deed[0]
	match what:
		Did.STICKER:
			await _until(func() -> bool: return game.sticker_picker() != null, 5.0)
			await _wait(0.4)
			var pick: int = deed[1]
			await _pad_to_control(game.sticker_picker().button(pick))
			await _pad(JOY_BUTTON_A)
			await _wait(0.4)
		Did.BRICK:
			var offer: int = deed[1]
			var turn: int = deed[2]
			var spot: Vector2i = deed[3]
			await _pad_brick(game, offer, turn, spot)
		Did.SKIP:
			await _pad_to_control(game.hud.skip_button)
			await _pad(JOY_BUTTON_A)
		Did.BUY:
			var toy: int = deed[1]
			var cell: Vector2i = deed[2]
			await _pad_to_control(game.hud.toy_buttons[toy])
			await _pad(JOY_BUTTON_A)
			await _pad_cursor_to(game, cell)
			await _pad(JOY_BUTTON_A)
			if game.build.mode != BuildInput.Mode.IDLE:
				await _pad(JOY_BUTTON_B)
		Did.UPGRADE, Did.SELL:
			var cell: Vector2i = deed[1]
			await _pad(JOY_BUTTON_X)
			await _pad_cursor_to(game, cell)
			await _pad(JOY_BUTTON_A)
			var target: Control = game.hud.tower.sell_button
			if what == Did.UPGRADE:
				var branch: int = deed[2]
				target = game.hud.tower.branch_a
				if game.hud.tower.branch_b.visible and branch == ToyCatalog.Branch.B:
					target = game.hud.tower.branch_b
			await _pad_to_control(target)
			await _pad(JOY_BUTTON_A)
			if what == Did.SELL and game.sim.combat.tower_at(cell) != null:
				await _pad(JOY_BUTTON_A)
			if game.build.selected != null:
				await _pad(JOY_BUTTON_B)


func _pad_brick(game: Game, offer: int, turn: int, spot: Vector2i) -> void:
	await _pad_to_control(game.hud.cards[offer])
	await _pad(JOY_BUTTON_A)
	for step: int in 4:
		if game.build.rotation == turn:
			break
		await _pad(JOY_BUTTON_X)
	for step: int in 40:
		var off: Vector2i = spot - game.build.origin
		if off == Vector2i.ZERO:
			break
		var screen: Vector2i = off if game.hud.is_portrait() else Vector2i(-off.y, off.x)
		if screen.x != 0:
			await _pad(JOY_BUTTON_DPAD_RIGHT if screen.x > 0 else JOY_BUTTON_DPAD_LEFT)
		else:
			await _pad(JOY_BUTTON_DPAD_DOWN if screen.y > 0 else JOY_BUTTON_DPAD_UP)
	await _pad(JOY_BUTTON_A)
	_expect(game.build.mode == BuildInput.Mode.IDLE, "the pad places the brick at %s" % spot)


## A run that writes down what is done in it.
class _PlanSim:
	extends TdSim

	var did: Array[Array] = []

	func place_brick(offer: int, rotation: int, origin: Vector2i) -> bool:
		var done: bool = super(offer, rotation, origin)
		if done:
			did.append([Did.BRICK, offer, rotation, origin])
		return done

	func skip_brick() -> bool:
		var done: bool = super()
		if done:
			did.append([Did.SKIP])
		return done

	func buy_toy(toy: int, cell: Vector2i) -> bool:
		var done: bool = super(toy, cell)
		if done:
			did.append([Did.BUY, toy, cell])
		return done

	func upgrade_toy(cell: Vector2i, branch: int = ToyCatalog.Branch.A) -> bool:
		var done: bool = super(cell, branch)
		if done:
			did.append([Did.UPGRADE, cell, branch])
		return done

	func sell_toy(cell: Vector2i) -> bool:
		var done: bool = super(cell)
		if done:
			did.append([Did.SELL, cell])
		return done

	func choose_sticker(index: int) -> bool:
		var done: bool = super(index)
		if done:
			did.append([Did.STICKER, index])
		return done
