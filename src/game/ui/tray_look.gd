class_name TrayLook
extends RefCounted
## The piece of furniture the shop of a run stands in, one for every room: a dark shelf in the
## bedroom, a kitchen cupboard, a bathroom cabinet, an old trunk and a potting bench.
## Colors only; the boards are drawn by TrayBody, the niches by ToyButton.

const CREAM: Color = Color("e2ddd0")
const PAPER: Color = Color("1a1e26")

## Boards of the frame, the back behind the niches, and the metal of the screws.
var body: Color
var back: Color
var metal: Color
## A niche in the light (the coins reach) and one in the dark.
var lit: Color
var dark: Color
## 0 smooth paint, 1 old wood.
var grain: float = 0.6


static func of(room: int) -> TrayLook:
	var look: TrayLook = TrayLook.new()
	match room:
		RoomCatalog.Room.KITCHEN:
			look._paint("1c2322", "101514", "4c4f48", "3a4745", "141a19", 0.35)
		RoomCatalog.Room.BATHROOM:
			look._paint("1a222a", "0f151a", "56636c", "36454f", "131a20", 0.1)
		RoomCatalog.Room.ATTIC:
			look._paint("261d17", "15100d", "6e5a38", "4c3d30", "1b1410", 1.0)
		RoomCatalog.Room.GARDEN:
			look._paint("1e231b", "11140f", "555a48", "3d4637", "161a13", 0.8)
		RoomCatalog.Room.CELLAR:
			look._paint("231c1a", "141010", "5a4a40", "443631", "191413", 0.7)
		_:
			look._paint("1d1c20", "121216", "4a4640", "3b3b44", "16161a", 0.5)
	return look


func _paint(
	of_body: String, of_back: String, of_metal: String, of_lit: String, of_dark: String, old: float
) -> void:
	body = Color(of_body)
	back = Color(of_back)
	metal = Color(of_metal)
	lit = Color(of_lit)
	dark = Color(of_dark)
	grain = old


## A slate on the furniture: the bugs of the wave, the numbers of a toy.
static func paper() -> StyleBoxFlat:
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = PAPER
	box.border_color = Palette.OUTLINE
	box.set_border_width_all(1)
	box.set_corner_radius_all(1)
	box.set_expand_margin_all(6.0)
	box.shadow_color = Color(Palette.BACKGROUND_DEEP, 0.35)
	box.shadow_size = 5
	box.shadow_offset = Vector2(0.0, 3.0)
	return box
