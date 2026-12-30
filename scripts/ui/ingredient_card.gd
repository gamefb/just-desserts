extends Button
## One topping in the pantry. Toggle it to put it on (or take it off) the plate.

signal inspected(id: String)

const Ingredients := preload("res://scripts/data/ingredients.gd")

var ingredient_id := ""


func _ready() -> void:
	mouse_entered.connect(_inspect)
	focus_entered.connect(_inspect)
	pressed.connect(_inspect)


func setup(id: String) -> void:
	ingredient_id = id
	var ing: Dictionary = Ingredients.ALL[id]
	var dodgy := Ingredients.is_dodgy(id)
	theme_type_variation = &"CardDodgy" if dodgy else &"Card"
	%Icon.texture = load(Ingredients.icon_path(id))
	%Name.text = ing["name"]
	_set_pill(%Taste, ing["taste"], true)
	_set_pill(%Looks, ing["looks"], true)
	_set_pill(%Queasy, ing["queasy"], dodgy)
	_set_pill(%Sus, ing["sus"], dodgy)
	var tag: String = ing["tag"]
	%Tag.visible = tag != ""
	if tag != "":
		%Tag.texture = load(Ingredients.tag_icon_path(tag))


func _set_pill(pill: Control, value: int, shown: bool) -> void:
	(pill.get_node("Value") as Label).text = signed(value)
	# Hidden pills keep their space so every card lines up.
	pill.modulate.a = 1.0 if shown else 0.0


func _inspect() -> void:
	inspected.emit(ingredient_id)


static func signed(value: int) -> String:
	return "+%d" % value if value > 0 else str(value)
