extends HBoxContainer
## One line of the verdict: "Taste 7 (needs 6)  +2 craving bonus  [check]".

const CHECK := preload("res://assets/ui/check.png")
const CROSS := preload("res://assets/ui/cross.png")


## [param good] is 1 for a check mark, -1 for a cross, 0 for no mark.
func setup(icon_path: String, text: String, note: String, good: int) -> void:
	%Icon.texture = load(icon_path)
	%Text.text = text
	%Note.text = note
	%Mark.texture = CHECK if good > 0 else CROSS
	%Mark.modulate.a = 0.0 if good == 0 else 1.0
