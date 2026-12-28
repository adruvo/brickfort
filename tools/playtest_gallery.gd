class_name PlaytestGallery
extends PlaytestHands
## The same moments every time, for before and after pictures of a visual change: the menu
## and its pages, the first build phase, and every room built and at its busiest. Runs with
## a fixed frame time, so two runs of the same rules show the same bugs at the same places.
##
##   tools\autoplay.cmd 1920x1080 gallery
##   tools\autoplay.cmd 1920x1080 galleryrooms    only the rooms, for a quick look
##   tools\autoplay.cmd 1920x1080 gallerylife     every room from the empty first wave to its loss
##   tools\autoplay.cmd 390x844 gallerycrowd     every bug in its thickest wave
##   tools\autoplay.cmd 1920x1080 filmlong      heavy waves at 1x and 3x: start, middle and end
##   tools\autoplay.cmd 390x844 evening         the two cards before a wave
##   tools\autoplay.cmd 390x844 cardpages-sk    all eight special cards, and a hole that is shut
##   tools\autoplay.cmd 1920x1080 acts          every special card and guest in its wave
##   tools\autoplay.cmd 390x844 cards           what a toy is, before it costs: touch, mouse, pad

const GALLERY_WAVE: int = 18
## The picture is taken once this many bugs walk, or after this many ticks.
const GALLERY_BUGS: int = 48
const GALLERY_TICKS: int = 1500
## Health of the bugs times this, so that a full rug is seen however good the bot is.
const GALLERY_TOUGH: float = 5.0
const FILM_WAVE: int = 18
const FILM_FRAMES: int = 60
## The long film: rooms and waves, and frames of the start, the middle and the end of a wave.
const FILM_ROOMS: Array[Vector2i] = [
	Vector2i(RoomCatalog.Room.KITCHEN, 18),
	Vector2i(RoomCatalog.Room.ATTIC, 17),
]
const FILM_PARTS: Vector3i = Vector3i(60, 120, 75)
const LIFE_WAVE: int = 14
## A crowd is this many bugs of one kind on the rug.
const CROWD_BUGS: int = 14


func _gallery(only_rooms: bool = false) -> void:
	if only_rooms:
		Save.data["unlocked"] = Array(MetaCatalog.ids())
		await _gallery_rooms()
		return
	await _wait(4.0)
	await _shot("menu")
	for page: String in ["Settings", "Shelf"]:
		await _press(page)
		await _wait(0.8)
		await _shot(page.to_lower())
		if page == "Settings":
			await _gallery_credits()
		await _key(KEY_ESCAPE)
		await _wait(0.6)
	Save.data["unlocked"] = Array(MetaCatalog.ids())
	RunRequest.reset()
	RunRequest.forced_seed = ROOM_SEED
	SceneRouter.go_to_game()
	await _wait(2.4)
	await _shot("first_build")
	await _key(KEY_ESCAPE)
	await _wait(0.8)
	await _shot("pause")
	await _key(KEY_ESCAPE)
	await _wait(0.6)
	await _gallery_rooms()
	if _failed:
		return
	SceneRouter.go_to_menu()
	await _wait(4.0)
	await _shot("menu_veteran")
	await _press("Rooms")
	await _wait(1.0)
	await _shot("rooms")
	# The other rooms behind the menu.
	for room: int in [RoomCatalog.Room.KITCHEN, RoomCatalog.Room.BATHROOM, RoomCatalog.Room.ATTIC]:
		Save.data["last"] = {"room": RoomCatalog.IDS[room], "rung": 0}
		SceneRouter.go_to_menu()
		await _wait(3.0)
		await _shot("menu_%s" % RoomCatalog.IDS[room])
	# Half of the shelf is owned, some stars are left.
	Save.data["unlocked"] = Array(MetaCatalog.ids()).slice(0, 9)
	Save.data["profile"]["stars"] = 15
	SceneRouter.go_to_menu()
	await _wait(1.5)
	await _press("Shelf")
	await _wait(1.0)
	await _shot("shelf_half")


## A heavy wave frame by frame: only what is hit may move, never the whole picture. Run it with
## --fixed-fps 30, or the time a picture takes to be saved falls between two frames.
func _film() -> void:
	Save.data["unlocked"] = Array(MetaCatalog.ids())
	_know_everything()
	RunRequest.reset()
	RunRequest.room = RoomCatalog.Room.KITCHEN
	RunRequest.forced_seed = ROOM_SEED
	SceneRouter.go_to_game()
	await _wait(2.0)
	var game: Game = _game()
	var bot: TdBot = TdBot.new(LATE_BOT_SEED, TdBot.Style.MAZER)
	game.sim.lives = 999
	_quiet_waves(game, bot, FILM_WAVE)
	bot.play_build(game.sim)
	game.build.reset()
	game.build.changed.emit()
	game.start_wave()
	game.sim.enemies.hp_mult *= GALLERY_TOUGH
	game.fast_forward(420)
	await _wait(1.0)
	for frame: int in FILM_FRAMES:
		await _shot("film")


## Heavy waves at the speed of the player, 1x and the highest: how it starts, its middle and how the
## last bugs go. Small files (jpg), out/autoplay/film. Run it with --fixed-fps 30.
func _film_long() -> void:
	Save.data["unlocked"] = Array(MetaCatalog.ids())
	_know_everything()
	var folder: String = ProjectSettings.globalize_path("%s/film" % OUT_DIR)
	DirAccess.make_dir_recursive_absolute(folder)
	for place: Vector2i in FILM_ROOMS:
		for speed: int in [1, Game.SPEEDS[-1]]:
			RunRequest.reset()
			RunRequest.room = place.x
			RunRequest.forced_seed = ROOM_SEED
			Game.chosen_speed = speed
			SceneRouter.go_to_game()
			await _wait(2.0)
			var game: Game = _game()
			var bot: TdBot = TdBot.new(LATE_BOT_SEED, TdBot.Style.MAZER)
			game.sim.lives = 999
			_quiet_waves(game, bot, place.y)
			bot.play_build(game.sim)
			game.build.reset()
			game.build.changed.emit()
			await _wait(1.0)
			var reel: String = "%s/%s_%dx" % [folder, RoomCatalog.IDS[place.x], speed]
			await _reel("%s_1start" % reel, FILM_PARTS.x, game.start_wave)
			game.sim.enemies.hp_mult *= GALLERY_TOUGH
			game.fast_forward(420)
			await _wait(1.0)
			await _reel("%s_2middle" % reel, FILM_PARTS.y, Callable())
			for slot: int in game.sim.enemies.count:
				game.sim.enemies.hp[slot] = minf(game.sim.enemies.hp[slot], 3.0)
			var ticks: int = 0
			while game.sim.enemies.alive_count + game.sim.enemies_waiting() > 4 and ticks < 9000:
				for slot: int in game.sim.enemies.count:
					game.sim.enemies.hp[slot] = minf(game.sim.enemies.hp[slot], 3.0)
				game.fast_forward(1)
				ticks += 1
			await _wait(0.4)
			await _reel("%s_3end" % reel, FILM_PARTS.z, Callable())
	Game.chosen_speed = 1


func _reel(file: String, frames: int, after_first: Callable) -> void:
	for frame: int in frames:
		if frame == 5 and after_first.is_valid():
			after_first.call()
		await RenderingServer.frame_post_draw
		var image: Image = get_viewport().get_texture().get_image()
		image.save_jpg("%s_%03d.jpg" % [file, frame], 0.93)


## Every room with all toys owned: the empty first wave, a fight as it begins and in the middle,
## a cleared build phase and the end of a lost run.
func _gallery_life() -> void:
	Save.data["unlocked"] = Array(MetaCatalog.ids())
	_know_everything()
	for room: int in RoomCatalog.COUNT:
		var id: String = RoomCatalog.IDS[room]
		RunRequest.reset()
		RunRequest.room = room
		RunRequest.forced_seed = ROOM_SEED
		SceneRouter.go_to_game()
		await _wait(2.0)
		var game: Game = _game()
		if game == null:
			return
		await _shot("%s_first" % id)
		var bot: TdBot = TdBot.new(LATE_BOT_SEED, TdBot.Style.MAZER)
		game.sim.lives = 999
		_quiet_waves(game, bot, LIFE_WAVE)
		game.build.reset()
		game.build.changed.emit()
		await _wait(1.6)
		await _shot("%s_offers" % id)
		bot.play_build(game.sim)
		game.build.reset()
		game.build.changed.emit()
		game.start_wave()
		game.sim.enemies.hp_mult *= GALLERY_TOUGH
		for part: int in 3:
			game.fast_forward(260)
			await _wait(1.2)
			game.hud.end_banner()
			await _wait(0.3)
			await _shot("%s_fight_%d" % [id, part + 1])
		game.sim.lives = 1
		for slot: int in game.sim.enemies.count:
			game.sim.enemies.hp[slot] *= 1000.0
		var ticks: int = 0
		while game.sim.phase == TdSim.Phase.WAVE and ticks < 9000:
			game.fast_forward(1)
			ticks += 1
		await _wait(1.4)
		await _shot("%s_lost" % id)
		await _wait(3.0)
		await _shot("%s_results" % id)
	await _gallery_win()


## The boss at the door of the kitchen, its end and the screen of a won run.
func _gallery_win() -> void:
	RunRequest.reset()
	RunRequest.room = RoomCatalog.Room.KITCHEN
	RunRequest.forced_seed = ROOM_SEED
	SceneRouter.go_to_game()
	await _wait(2.0)
	var game: Game = _game()
	var bot: TdBot = TdBot.new(LATE_BOT_SEED, TdBot.Style.MAZER)
	game.sim.lives = 999
	_quiet_waves(game, bot, WaveTable.COUNT)
	bot.play_build(game.sim)
	game.build.reset()
	game.build.changed.emit()
	game.start_wave()
	var ticks: int = 0
	while TdAreas.boss_of(game.sim.enemies) < 0 and ticks < 9000:
		game.fast_forward(1)
		ticks += 1
	await _wait(1.0)
	await _shot("win_boss")
	game.sim.enemies.hp_mult *= 0.01
	while game.sim.phase == TdSim.Phase.WAVE and ticks < 30000:
		for slot: int in game.sim.enemies.count:
			game.sim.enemies.hp[slot] = minf(game.sim.enemies.hp[slot], 1.0)
		game.fast_forward(1)
		ticks += 1
	await _wait(1.4)
	await _shot("win_moment")
	await _wait(6.0)
	await _shot("win_results")


## The two cards before a wave, looked at, pushed aside and picked, and the keepsakes on the room
## select screen.
func _gallery_evening() -> void:
	Save.data["unlocked"] = Array(MetaCatalog.ids())
	_know_everything()
	for id: String in RoomCatalog.IDS:
		Save.data["rooms"][id] = {"best_wave": 20, "wins": 1, "rung": 0}
	Save.data["profile"]["best_wave"] = 20
	MetaProgress.mark_keepsake(Save.data, 0, KeepsakeCatalog.Keepsake.LIST)
	SceneRouter.go_to_menu()
	await _wait(2.5)
	await _press("Rooms")
	await _wait(1.0)
	await _shot("keepsakes")
	var game: Game = await _evening_game(RoomCatalog.Room.BATHROOM, 8)
	if game == null:
		return
	for wave: int in Evening.CHOICES:
		# With twenty hearts the bot may lose before the last table, and then there are no cards.
		game.sim.lives = 999
		_quiet_waves(game, TdBot.new(LATE_BOT_SEED, TdBot.Style.MAZER), wave)
		_take_sticker(game)
		game.evening.offer()
		await _wait(0.12)
		if wave == Evening.CHOICES[0]:
			await _shot("choice_dealt")
		await _wait(0.8)
		var page: CardsPage = game.evening.page
		_expect(page != null, "two cards lie on the table before wave %d" % wave)
		if page == null:
			return
		await _shot("choice_%d" % wave)
		await _press("Look")
		await _wait(0.4)
		_expect(page.is_aside(), "the cards can be pushed aside")
		if wave == Evening.CHOICES[0]:
			await _shot("choice_aside")
		await _press("Look")
		await _wait(0.4)
		await _click(_center(page.card(1)))
		await _wait(0.6)
		_expect(not game.sim.cards.is_open(game.sim), "a click takes a card")
		_expect(game.sim.plan.evening.picks[wave] == 1, "it is the card that was clicked")
		await _shot("choice_%d_picked" % wave)


## All eight special cards, each once as the hard one, and two doors with both open and with either
## one shut.
func _gallery_card_pages() -> void:
	Save.data["unlocked"] = Array(MetaCatalog.ids())
	_know_everything()
	var game: Game = await _evening_game(RoomCatalog.Room.BEDROOM, 8)
	if game == null:
		return
	for index: int in CardCatalog.SPECIALS.size():
		var other: int = (index + 3) % CardCatalog.SPECIALS.size()
		var cards: Array[WaveCard] = []
		for card: int in [CardCatalog.SPECIALS[index], CardCatalog.SPECIALS[other]]:
			var dealt: WaveCard = WaveCard.special(card, WaveCard.new(), 0)
			dealt.hard = not cards.is_empty()
			dealt.gift = CardCatalog.GIFTS[card]
			dealt.many = CardCatalog.amount(dealt.gift, 17, dealt.hard)
			cards.append(dealt)
		game.sim.plan.evening._tables[game.sim.wave] = cards
		game.evening.offer()
		await _wait(1.0)
		await _shot("page_%s" % CardCatalog.IDS[cards[1].card])
		UiOverlay.close(game.evening.page)
		game.evening.page = null
		await _wait(0.3)
	game = await _evening_game(RoomCatalog.Room.BEDROOM, 9)
	_lay_act(game, CardCatalog.Card.TWO_DOORS)
	await _wait(1.0)
	await _shot("doors_open")
	for hole: int in [0, 1, -1]:
		await _press("Holes")
		await _wait(0.8)
		_expect(game.sim.cards.shut_hole() == hole, "the button turns to hole %d" % hole)
		await _shot("doors_shut_%d" % (hole + 1))


## Every special card and guest: how its wave looks while it is built for, and three moments of it.
func _gallery_acts() -> void:
	Save.data["unlocked"] = Array(MetaCatalog.ids())
	_know_everything()
	for card: int in CardCatalog.COUNT:
		if card == CardCatalog.Card.CROWD:
			continue
		var game: Game = await _evening_game(card % RoomCatalog.COUNT, 9)
		if game == null:
			return
		var id: String = CardCatalog.IDS[card]
		_lay_act(game, card)
		await _wait(1.0)
		await _shot("act_%s_build" % id)
		game.start_wave()
		game.sim.enemies.hp_mult *= GALLERY_TOUGH
		game.sim.lives = 999
		for part: int in 3:
			game.fast_forward(150)
			await _wait(1.6)
			await _shot("act_%s_%d" % [id, part + 1])


## A short film for Godot's own movie writer (--write-movie): a choice, then the acts that move
## most.
func _film_evening() -> void:
	Save.data["unlocked"] = Array(MetaCatalog.ids())
	_know_everything()
	# With the ticks that pass before the camera runs.
	var acts: Dictionary[int, int] = {
		CardCatalog.Card.MOVING_DAY: 180,
		CardCatalog.Card.MOTHS: 60,
		CardCatalog.Card.TUNNEL: 330,
		CardCatalog.Card.LIGHTS_OUT: 150,
		CardCatalog.Card.WEAVER: 270,
	}
	var game: Game = await _evening_game(RoomCatalog.Room.KITCHEN, 8)
	if game == null:
		return
	game.evening.offer()
	await _wait(3.0)
	await _mouse_move(_center(game.evening.page.card(1)))
	await _wait(1.0)
	await _click(_center(game.evening.page.card(1)))
	await _wait(1.5)
	for act: int in acts:
		game = await _evening_game(act % RoomCatalog.COUNT, 9)
		_lay_act(game, act)
		await _wait(1.2)
		game.start_wave()
		game.sim.enemies.hp_mult *= 2.0
		game.sim.lives = 999
		game.fast_forward(acts[act])
		await _wait(10.0)


## Plays the wave that comes with this card, and builds for it.
func _lay_act(game: Game, card: int) -> void:
	var played: WaveCard = WaveCard.special(card, WaveCard.new(), 1)
	game.sim.plan.evening._dealt[game.sim.wave] = played
	game.sim.cards.lay(game.sim)
	TdBot.new(LATE_BOT_SEED, TdBot.Style.MAZER).play_build(game.sim)
	game.room.refresh()
	game.build.reset()
	game.build.changed.emit()


func _evening_game(room: int, wave: int) -> Game:
	RunRequest.reset()
	RunRequest.room = room
	RunRequest.forced_seed = ROOM_SEED
	SceneRouter.go_to_game()
	await _wait(2.0)
	var game: Game = _game()
	if game != null:
		_quiet_waves(game, TdBot.new(LATE_BOT_SEED, TdBot.Style.MAZER), wave)
		_take_sticker(game)
	return game


func _take_sticker(game: Game) -> void:
	if game.sim.needs_sticker():
		game.sim.choose_sticker(0)


## The card of a toy with all fourteen on sale: by finger, mouse and pad, with bricks on offer,
## without, and while a wave runs. Looking never costs a coin.
func _gallery_cards() -> void:
	Save.data["unlocked"] = Array(MetaCatalog.ids())
	_know_everything()
	RunRequest.reset()
	RunRequest.room = RoomCatalog.Room.KITCHEN
	RunRequest.forced_seed = ROOM_SEED
	SceneRouter.go_to_game()
	await _wait(2.0)
	var game: Game = _game()
	if game == null:
		return
	var bot: TdBot = TdBot.new(LATE_BOT_SEED, TdBot.Style.MAZER)
	_quiet_waves(game, bot, 7)
	game.sim.coins = 100
	game.build.reset()
	game.build.changed.emit()
	await _wait(1.0)
	var card: ToyCard = game.hud.toy_card
	await _tap(_center(game.hud.toy_buttons[ToyCatalog.Toy.FROG]))
	await _wait(0.4)
	_expect(card.visible and card.toy_name() == tr("TOY_FROG"), "a tap tells what the toy is")
	_expect(game.sim.coins == 100, "a tap on a niche costs nothing")
	await _shot("card_touch")
	await _tap(_cell_point(game, Vector2i(TdGrid.WIDTH - 1, 0)))
	await _wait(0.3)
	_expect(game.sim.coins == 100, "a tap on the floor costs nothing")
	await _shot("card_wrong_place")
	await _tap(_center(card))
	await _wait(0.3)
	_expect(not card.visible and game.build.armed_toy < 0, "a tap on the card puts the toy back")
	await _tap(_center(game.hud.toy_buttons[ToyCatalog.Toy.TRAIN]))
	await _wait(0.4)
	await _shot("card_too_dear")
	await _tap(_center(card))
	await _mouse_move(_center(game.hud.toy_buttons[ToyCatalog.Toy.JACK]))
	await _wait(0.5)
	_expect(card.visible and card.toy_name() == tr("TOY_JACK"), "the mouse tells what a toy is")
	await _shot("card_mouse")
	await _mouse_move(Vector2(200.0, 420.0))
	await _wait(0.3)
	_expect(not card.visible, "the card goes with the mouse")
	UiOverlay.focus(game.hud.toy_buttons[ToyCatalog.Toy.WATER])
	await _pad(JOY_BUTTON_DPAD_RIGHT)
	await _wait(0.3)
	_expect(card.visible and card.toy_name() == tr("TOY_PLANE"), "the pad tells what a toy is")
	await _shot("card_pad")
	await _pad(JOY_BUTTON_A)
	await _wait(0.3)
	_expect(card.visible and game.sim.coins == 100, "the pad takes the toy, nothing is paid")
	await _shot("card_pad_held")
	await _pad(JOY_BUTTON_B)
	while game.sim.can_place_bricks():
		game.build.skip()
	await _wait(0.5)
	await _shot("card_note_before_the_wave")
	await _tap(_center(game.hud.toy_buttons[ToyCatalog.Toy.PAINT]))
	await _wait(0.4)
	await _shot("card_without_bricks")
	await _tap(_center(card))
	game.start_wave()
	game.fast_forward(200)
	await _wait(0.6)
	game.hud.end_banner()
	await _tap(_center(game.hud.toy_buttons[ToyCatalog.Toy.LENS]))
	await _wait(0.4)
	await _shot("card_in_a_wave")


## Every bug in the wave that brings the most of it, at the moment the way is full.
func _gallery_crowd() -> void:
	Save.data["unlocked"] = Array(MetaCatalog.ids())
	_know_everything()
	for kind: int in EnemyCatalog.COUNT:
		if EnemyCatalog.is_boss(kind):
			continue
		var best: Vector3i = _thickest(kind)
		if best.z == 0:
			continue
		RunRequest.reset()
		RunRequest.room = best.x
		RunRequest.forced_seed = ROOM_SEED
		SceneRouter.go_to_game()
		await _wait(1.6)
		var game: Game = _game()
		if game == null:
			return
		var bot: TdBot = TdBot.new(LATE_BOT_SEED, TdBot.Style.MAZER)
		game.sim.lives = 999
		_quiet_waves(game, bot, best.y)
		bot.play_build(game.sim)
		game.build.reset()
		game.build.changed.emit()
		game.start_wave()
		game.sim.enemies.hp_mult *= GALLERY_TOUGH
		var ticks: int = 0
		while _walking(game, kind) < mini(CROWD_BUGS, best.z) and ticks < GALLERY_TICKS * 2:
			game.fast_forward(1)
			ticks += 1
		await _wait(1.5)
		game.hud.end_banner()
		await _wait(0.5)
		await _shot("crowd_%s_%s" % [EnemyCatalog.IDS[kind], RoomCatalog.IDS[best.x]])


## Room, wave and number of the thickest wave of a bug.
func _thickest(kind: int) -> Vector3i:
	var best: Vector3i = Vector3i.ZERO
	for room: int in RoomCatalog.COUNT:
		var plan: WavePlan = WavePlan.create(room, 0)
		for wave: int in range(2, WaveTable.COUNT):
			for entry: Vector2i in plan.summary(wave):
				if entry.x == kind and entry.y > best.z:
					best = Vector3i(room, wave, entry.y)
	return best


func _walking(game: Game, kind: int) -> int:
	var count: int = 0
	for slot: int in game.sim.enemies.count:
		count += int(game.sim.enemies.alive[slot] != 0 and game.sim.enemies.kind[slot] == kind)
	return count


func _know_everything() -> void:
	for hint: String in [
		"brick", "toy", "start", "belt", "pipe", "middle", "wagon", "upgrade", "door"
	]:
		MetaProgress.mark_hint(Save.data, hint)
	for id: String in RoomCatalog.IDS:
		Save.data["rooms"][id] = {"best_wave": 20, "wins": 1, "rung": 0, "losses": 0}


func _gallery_rooms() -> void:
	_know_everything()
	for room: int in RoomCatalog.COUNT:
		await _gallery_room(room)
		if _failed:
			return


func _gallery_credits() -> void:
	# The button is far down the list, out of reach of a click.
	var button: Button = _find("Credits") as Button
	if button == null:
		return
	button.pressed.emit()
	await _wait(0.8)
	await _shot("credits")
	await _key(KEY_ESCAPE)
	await _wait(0.6)


func _gallery_room(room: int) -> void:
	RunRequest.reset()
	RunRequest.room = room
	RunRequest.forced_seed = ROOM_SEED
	SceneRouter.go_to_game()
	await _wait(1.6)
	var game: Game = _game()
	if game == null:
		return
	var id: String = RoomCatalog.IDS[room]
	var bot: TdBot = TdBot.new(LATE_BOT_SEED, TdBot.Style.MAZER)
	game.sim.lives = 999
	_quiet_waves(game, bot, GALLERY_WAVE)
	bot.play_build(game.sim)
	game.build.reset()
	game.build.changed.emit()
	await _wait(1.2)
	await _shot("%s_built" % id)
	game.start_wave()
	game.sim.enemies.hp_mult *= GALLERY_TOUGH
	var ticks: int = 0
	while game.sim.enemies.alive_count < GALLERY_BUGS and ticks < GALLERY_TICKS:
		game.fast_forward(1)
		ticks += 1
	await _wait(1.0)
	game.hud.end_banner()
	await _wait(0.6)
	await _shot("%s_busy" % id)
	# The reach of a toy in the thick of it.
	game.build.selected = game.sim.combat.towers[0]
	game.build.update_view()
	await _wait(0.4)
	await _shot("%s_reach" % id)
