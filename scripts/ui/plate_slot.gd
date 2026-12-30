extends Button
## One of the four topping slots on the plate. Press it to take the topping off.

const Ingredients := preload("res://scripts/data/ingredients.gd")

var ingredient_id := ""


func set_ingredient(id: String) -> void:
	ingredient_id = id
	%Icon.texture = load(Ingredients.icon_path(id)) if id != "" else null
	tooltip_text = "" if id == "" else "Remove %s" % Ingredients.ALL[id]["name"]
