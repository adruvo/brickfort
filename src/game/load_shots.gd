class_name LoadShots
extends RefCounted
## What it looks like when a bug loses what it carried (LuggageCatalog) and when the finger of the
## player hits one.


static func unpack(fx: FxLayer, item: int, at: Vector2, coins: int) -> void:
	var low: Vector3 = RoomSpace.world(at.x, at.y, 0.5)
	var ground: Vector3 = RoomSpace.world(at.x, at.y, 0.06)
	match item:
		LuggageCatalog.Item.BISCUIT:
			fx.burst(low, LuggageModels.DOUGH, 12, 2.8, 1.3)
			fx.number(low + Vector3.UP * 0.7, "+%d" % coins, GameColors.GOLD)
		LuggageCatalog.Item.BALLOON:
			var high: Vector3 = RoomSpace.world(at.x, at.y, EnemyLayer.BALLOON_HIGH + 1.3)
			fx.burst(high, LuggageModels.RUBBER, 12, 3.2, 1.2)
			fx.hit(high, 0.6, Color("eae0ca"), FxLayer.Hit.STAR, 0.2)
		LuggageCatalog.Item.FIRECRACKER:
			fx.hit(low, 1.0, Color("d4a64b"), FxLayer.Hit.STAR, 0.26)
			fx.scraps(low, RoomMoments.SCRAPS, 18, 4.2)
		LuggageCatalog.Item.CAP:
			fx.hit(low, 0.6, LuggageModels.CAP, FxLayer.Hit.STAR, 0.2)
			fx.burst(low, LuggageModels.CAP, 5, 3.4, 1.2)
		LuggageCatalog.Item.JAM:
			fx.hit(low, 0.8, LuggageModels.JAM, FxLayer.Hit.SPLAT, 0.3)
		LuggageCatalog.Item.BRICK:
			fx.ring(ground, 1.0, GameColors.BRICKS[1], 0.5)
			fx.number(low + Vector3.UP * 0.8, _tr("LOAD_BRICK_SHOUT"), GameColors.BRICKS[1])
		LuggageCatalog.Item.MUSIC_BOX:
			fx.ring(ground, 2.6, Color("b5bcc6"), 0.8)
			fx.number(low + Vector3.UP * 0.8, _tr("LOAD_MUSIC_BOX_SHOUT"), Color("eae0ca"))


## A bug that popped from it flies away from the player, off the rug.
static func flick(view: RoomView, kind: int, at: Vector2, popped: bool) -> void:
	var spot: Vector3 = RoomSpace.world(at.x, at.y, EnemyModels.DRAW_HEIGHT[kind] + 0.25)
	view.hand.flick(spot)
	view.fx.hit(spot, 0.55, Color("eae0ca"), FxLayer.Hit.STAR, 0.18)
	if popped:
		var eye: Vector3 = view.enemies.eye
		view.enemies.last_moments.fling(kind, spot, -Vector3(eye.x, 0.0, eye.z).normalized())


static func _tr(key: String) -> String:
	return TranslationServer.translate(key)


## What happens on the way of the bugs: the pipe, clay, fireflies, the stag and trains.
static func ground(view: RoomView, kind: int, look: int, at: Vector2, radius: float) -> void:
	var full: float = view.calm()
	var fx: FxLayer = view.fx
	var low: Vector3 = RoomSpace.world(at.x, at.y, 0.25)
	match kind:
		TdEvents.Kind.PIPE:
			fx.burst(low, Color("5c929d"), roundi(6.0 * full), 2.0)
		TdEvents.Kind.LUMP:
			var clay: Color = GameColors.TOYS[ToyCatalog.Toy.CLAY]
			if look == ToyCatalog.Branch.B:
				clay = Color("cc7744")
			fx.ring(RoomSpace.world(at.x, at.y, 0.07), radius, Color(clay, full), 0.35)
			fx.burst(low, clay, roundi(9.0 * full), 2.8)
		TdEvents.Kind.GLOW:
			var glow: Color = Color(Color("e2d9c3"), 0.7 * full)
			fx.ring(RoomSpace.world(at.x, at.y, 0.4), radius, glow, 0.5)
		TdEvents.Kind.CHARGE:
			fx.number(RoomSpace.world(at.x, at.y, 2.2), "!", Color("bd4e42"), true)
			fx.burst(low, Color("d6cdb8"), 14, 3.0)
		TdEvents.Kind.CURL:
			fx.burst(low, Color("abb2bc"), roundi(5.0 * full), 1.8)
		TdEvents.Kind.RAM:
			fx.burst(low, Color("dcc292"), roundi(6.0 * full), 3.0)
