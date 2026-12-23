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
			fx.hit(high, 0.6, Color("ffd9dc"), FxLayer.Hit.STAR, 0.2)
		LuggageCatalog.Item.FIRECRACKER:
			fx.hit(low, 1.0, Color("ffcf3a"), FxLayer.Hit.STAR, 0.26)
			fx.confetti(low, RoomMoments.CONFETTI, 18, 4.2)
		LuggageCatalog.Item.JAM:
			fx.hit(low, 0.8, LuggageModels.JAM, FxLayer.Hit.SPLAT, 0.3)
		LuggageCatalog.Item.BRICK:
			fx.ring(ground, 1.0, GameColors.BRICKS[1], 0.5)
			fx.number(low + Vector3.UP * 0.8, _tr("LOAD_BRICK_SHOUT"), GameColors.BRICKS[1])
		LuggageCatalog.Item.MUSIC_BOX:
			fx.ring(ground, 2.6, Color("c79bff"), 0.8)
			fx.number(low + Vector3.UP * 0.8, _tr("LOAD_MUSIC_BOX_SHOUT"), Color("ff9fd0"))


## A bug that popped from it flies away from the player, off the rug.
static func flick(view: RoomView, kind: int, at: Vector2, popped: bool) -> void:
	var spot: Vector3 = RoomSpace.world(at.x, at.y, EnemyModels.DRAW_HEIGHT[kind] + 0.25)
	view.hand.flick(spot)
	view.fx.hit(spot, 0.55, Color("fff3c4"), FxLayer.Hit.STAR, 0.18)
	if popped:
		var eye: Vector3 = view.enemies.eye
		view.enemies.last_moments.fling(kind, spot, -Vector3(eye.x, 0.0, eye.z).normalized())


static func _tr(key: String) -> String:
	return TranslationServer.translate(key)
