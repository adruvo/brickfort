class_name InsectParts
extends RefCounted
## Legs, feelers and eyes of the bugs, as real insects have them: bent legs with knees that swing
## from the hip (weight 1 and -1, 0.7 near the hip), small dark eyes and no faces.

const EYE: Color = Color("08070a")


## One leg of three parts: up to the knee, down to the ankle, a foot.
static func leg(
	kit: MeshKit,
	hip: Vector3,
	knee: Vector3,
	foot: Vector3,
	thick: float,
	color: Color,
	group: float
) -> void:
	kit.anim(0.7 * group)
	kit.rod(hip, knee, thick * 1.35, thick, color, 5)
	kit.anim(group)
	var ankle: Vector3 = knee.lerp(foot, 0.78) + Vector3(0.0, 0.012, 0.0)
	kit.rod(knee, ankle, thick, thick * 0.55, color.darkened(0.15), 4)
	kit.rod(ankle, foot, thick * 0.55, thick * 0.3, color.darkened(0.3), 4)
	kit.anim(0.0)


## Pairs of legs that fan out: front ones forward, hind ones back.
static func legs(
	kit: MeshKit,
	pairs: int,
	from: Vector3,
	span: float,
	reach: float,
	knee: float,
	thick: float,
	color: Color,
	fan: float = 0.55
) -> void:
	for pair: int in pairs:
		var t: float = float(pair) / float(maxi(pairs - 1, 1)) * 2.0 - 1.0
		for side: float in [-1.0, 1.0]:
			var group: float = 1.0 if (pair % 2 == 0) == (side > 0.0) else -1.0
			var way: Vector3 = Vector3(side, 0.0, -t * fan).normalized()
			var hip: Vector3 = from + Vector3(side * 0.03, 0.0, -t * span)
			var long: float = reach * (1.0 + 0.18 * absf(t))
			var bend: Vector3 = hip + way * long * 0.45 + Vector3.UP * knee
			var foot: Vector3 = Vector3(hip.x, 0.0, hip.z) + way * long + Vector3(0.0, 0.01, 0.0)
			leg(kit, hip, bend, foot, thick, color, group)


static func feelers(
	kit: MeshKit, from: Vector3, long: float, spread: float, rise: float, thick: float, color: Color
) -> void:
	for side: float in [-1.0, 1.0]:
		var root: Vector3 = from + Vector3(side * 0.025, 0.0, 0.0)
		var elbow: Vector3 = root + Vector3(side * spread * 0.55, rise, long * 0.42)
		var tip: Vector3 = root + Vector3(side * spread, rise * 0.55, long)
		kit.anim(MeshKit.THIN)
		kit.rod(root, elbow, thick, thick * 0.8, color, 4)
		kit.rod(elbow, tip, thick * 0.8, thick * 0.4, color, 4)
		kit.anim(0.0)


## Two dark eyes that shine. at is the one on the +X side.
static func eyes(kit: MeshKit, at: Vector3, radii: Vector3, color: Color = EYE) -> void:
	kit.finish(MeshKit.Finish.LAMP)
	for side: float in [-1.0, 1.0]:
		kit.ball(Vector3(side * at.x, at.y, at.z), radii, color, 8, 5)
	kit.finish(MeshKit.Finish.PLASTIC)
