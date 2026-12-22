class_name TrayLook
extends RefCounted
## The piece of furniture the shop of a run stands in, one for every room: a toy shelf in the
## bedroom, a painted kitchen cupboard, a bathroom cabinet, an old trunk and a potting bench.
## Colors only; the boards are drawn by TrayBody, the niches by ToyButton.

const CREAM: Color = Color("fff4dc")
const PAPER: Color = Color("f2e3c4")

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
			look._paint("4f9aa0", "2c5a64", "f0d9a0", "ffe9b8", "234853", 0.3)
		RoomCatalog.Room.BATHROOM:
			look._paint("8fc9d6", "3d7f93", "f2f7fa", "fdf0cf", "2f6679", 0.18)
		RoomCatalog.Room.ATTIC:
			look._paint("7d4a2f", "3c2320", "d9a441", "ffdca0", "2b1919", 1.0)
		RoomCatalog.Room.GARDEN:
			look._paint("a98a58", "51603a", "c9ced6", "fff0bd", "3d4a2d", 0.9)
		_:
			look._paint("c08048", "6b4030", "f5d58a", "ffe6b0", "4e2d26", 0.6)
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


## A note on the furniture that holds dark text: the bugs of the wave, the numbers of a toy.
static func paper() -> StyleBoxFlat:
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = PAPER
	box.border_color = Color("e2c793")
	box.border_width_bottom = 4
	box.set_corner_radius_all(12)
	box.set_expand_margin_all(6.0)
	box.shadow_color = Color(Palette.BACKGROUND_DEEP, 0.35)
	box.shadow_size = 5
	box.shadow_offset = Vector2(0.0, 3.0)
	return box
