extends VBoxContainer
## A topping shown in the morning delivery list.

const Ingredients := preload("res://scripts/data/ingredients.gd")
const DODGY_COLOR := Color("3b8046")


func setup(id: String) -> void:
	%Icon.texture = load(Ingredients.icon_path(id))
	%Name.text = Ingredients.ALL[id]["name"]
	if Ingredients.is_dodgy(id):
		%Name.add_theme_color_override("font_color", DODGY_COLOR)
