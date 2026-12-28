class_name TowerPanel
extends VBoxContainer
## The part of the tray for the toy the player tapped: its numbers, the two ways to upgrade
## it, selling and closing.

## After the first upgrade only branch_a is left, with the chosen branch on it.
var branch_a: BranchCard = BranchCard.new()
var branch_b: BranchCard = BranchCard.new()
var sell_button: Button = Button.new()
var close_button: Button = Button.new()
## Set by BuildInput after a first press on Sell that would lose coins: the button asks.
var sell_asks: bool = false

var _title: Label = Label.new()
var _branches: BoxContainer = BoxContainer.new()
var _top_level: Label = Label.new()


func _init() -> void:
	name = "Tower"
	add_theme_constant_override("separation", 8)
	var paper: StyleBoxFlat = TrayLook.paper()
	draw.connect(func() -> void: draw_style_box(paper, Rect2(Vector2.ZERO, size)))
	_title.theme_type_variation = &"SmallBoldLabel"
	_title.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title.size_flags_stretch_ratio = 2.2
	_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_title.add_theme_constant_override("line_spacing", -3)
	var buttons: HBoxContainer = HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 12)
	add_child(buttons)
	buttons.add_child(_title)
	_branches.add_theme_constant_override("separation", 10)
	add_child(_branches)
	for card: BranchCard in [branch_a, branch_b]:
		_branches.add_child(card)
	branch_a.name = "BranchA"
	branch_b.name = "BranchB"
	_top_level.theme_type_variation = &"DimLabel"
	_top_level.text = "HUD_MAX_LEVEL"
	_top_level.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_top_level.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_top_level.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_top_level.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_top_level.custom_minimum_size = Vector2(0.0, 72.0)
	_branches.add_child(_top_level)
	sell_button.name = "Sell"
	sell_button.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	close_button.name = "CloseTower"
	close_button.text = "COMMON_CLOSE"
	for button: Button in [sell_button, close_button]:
		button.custom_minimum_size.y = 92.0
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		Letters.put(button, 26)
		buttons.add_child(button)


func set_portrait(portrait: bool) -> void:
	_branches.vertical = not portrait


func first_focus() -> Control:
	for card: BranchCard in [branch_a, branch_b]:
		if card.visible and not card.disabled:
			return card
	return sell_button


## Shows the toy: what it does now, what the upgrades cost, what selling pays.
func show_tower(sim: TdSim, tower: TdTower) -> void:
	var toy: int = tower.toy
	var title: String = tr(ToyCatalog.name_key(toy))
	if tower.level > 0:
		title = tr(ToyCatalog.branch_name_key(toy, tower.branch))
	_title.text = tr("HUD_TOWER").format({"name": title, "level": tower.level + 1})
	_title.text += "\n" + stats_text(sim, tower)
	var price: int = sim.upgrade_price(tower)
	var affordable: bool = sim.coins >= price
	branch_a.visible = price > 0
	var joins: bool = TdJoin.is_open(sim, tower)
	branch_b.visible = (price > 0 and tower.level == 0) or joins
	_top_level.visible = price <= 0 and not joins
	if joins:
		branch_b.show_join(tower, TdJoin.partner(sim, tower))
	if price > 0 and tower.level >= ToyCatalog.MAX_LEVEL:
		branch_a.show_turn(tower.branch, tower.turns, price, affordable)
	elif price > 0:
		var first: int = tower.branch if tower.level > 0 else ToyCatalog.Branch.A
		branch_a.show_branch(toy, first, tower.level, price, affordable)
		branch_b.show_branch(toy, ToyCatalog.Branch.B, tower.level, price, affordable)
	var sell_key: String = "HUD_SELL_SURE" if sell_asks else "HUD_SELL"
	sell_button.text = "%s\n+%d" % [tr(sell_key), sim.sell_value(tower)]
	if sim.plan.is_puzzle():
		# No coins and no upgrades here: the toy is as it came out of the box.
		_top_level.visible = false
		sell_button.text = tr("PUZZLE_TAKE_BACK")


## "Damage 8, range 2.6", with what the toy dealt so far; a drum shows its tempo instead.
func stats_text(sim: TdSim, tower: TdTower) -> String:
	if tower.wet:
		return tr("HUD_UNDER_WATER")
	if tower.off:
		var asleep: bool = sim.combat.moonlight and TdWhims.drowses(sim.grid, tower.cell)
		return tr("HUD_DROWSY" if asleep else "HUD_QUARREL")
	var values: Dictionary[String, String] = {
		"damage": _number(sim.combat.damage_of(tower)),
		"range": _number(sim.combat.reach_of(tower)),
		"tempo": str(roundi(ToyCatalog.special(tower.toy, tower.variant()) * 100.0)),
	}
	var key: String = "HUD_STATS_DRUM" if ToyCatalog.is_support(tower.toy) else "HUD_STATS"
	if key == "HUD_STATS" and sim.combat.damage_of(tower) <= 0.0:
		# The frog swallows: "damage 0" would read like a useless toy.
		key = "HUD_STATS_RANGE"
	var text: String = tr(key).format(values)
	var dealt: int = sim.combat.stats.row_damage(tower.row)
	if dealt > 0:
		text += "\n" + tr("HUD_DEALT").format({"damage": dealt})
	return text


static func _number(value: float) -> String:
	return String.num(value, 1).trim_suffix(".0")
