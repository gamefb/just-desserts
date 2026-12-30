extends Control
## A customer walks in, says their piece, and orders. Everything they say is
## a clue: one line hints at their craving, one at their weak spot.

const Customers := preload("res://scripts/data/customers.gd")
const Dishes := preload("res://scripts/data/dishes.gd")
const Ingredients := preload("res://scripts/data/ingredients.gd")

const TYPING_SPEED := 55.0      # characters per second

var _typing: Tween
var _last_tick := 0


func _ready() -> void:
	var c: Dictionary = Game.customer
	var dish: Dictionary = Dishes.ALL[c["dish"]]
	%Portrait.texture = load(Customers.portrait_path(c["id"], "idle"))
	%Name.text = c["name"]
	%Title.text = c["title"]

	# Inspectors are in disguise, so they get the same red tag as the rude ones.
	var nice: bool = c["kind"] == "nice"
	%GrudgeTag.theme_type_variation = &"PillQueasy" if nice else &"PillTaste"
	%GrudgeTag.get_node("Text").text = "REGULAR" if nice else "GRUDGE"
	%Grudge.text = c["grudge"]

	%DishIcon.texture = load(Dishes.icon_path(c["dish"]))
	%DishName.text = "Order: %s" % dish["name"]
	%DishPerk.text = "%s toppings get +1 Taste on a %s." % [
		Ingredients.tag_name(dish["tag"]), String(dish["name"]).to_lower()]
	%NeedTaste.setup("res://assets/ui/stat_taste.png", "Taste %d+" % c["taste"])
	%NeedLooks.setup("res://assets/ui/stat_looks.png", "Looks %d+" % c["looks"])
	%NeedTough.setup("res://assets/ui/stat_queasy.png", "Queasy %d+" % c["tough"])
	%Thought.text = "(%s)" % c["thought"]

	var clues: Array = c["clues"]
	%Speech.text = "%s\n\n[color=#96283a]%s[/color] %s\n\n%s" % [
		c["greeting"], dish["order"], clues[0], clues[1]]
	%Speech.visible_characters = 0
	var total: int = %Speech.get_total_character_count()
	_typing = create_tween()
	_typing.tween_method(_type_to, 0, total, total / TYPING_SPEED)
	%KitchenButton.pressed.connect(Game.go_to_kitchen)


func _type_to(count: int) -> void:
	%Speech.visible_characters = count
	if count - _last_tick >= 3:
		_last_tick = count
		Sfx.play("tick", randf_range(0.9, 1.15))


## Click anywhere to finish the speech instantly.
func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and _typing and _typing.is_running():
		_typing.kill()
		%Speech.visible_characters = -1
