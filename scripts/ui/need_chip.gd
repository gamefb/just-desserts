extends PanelContainer
## A small icon-and-text chip, e.g. "Taste 6+".


func setup(icon_path: String, text: String) -> void:
	%Icon.texture = load(icon_path)
	%Text.text = text
