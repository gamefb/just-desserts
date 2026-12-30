extends HBoxContainer
## A labelled bar with a target notch: "Taste [#####|   ] 5/6".

const STATS := {
	"taste": {"name": "Taste", "icon": "res://assets/ui/stat_taste.png", "meter": &"MeterTaste"},
	"looks": {"name": "Looks", "icon": "res://assets/ui/stat_looks.png", "meter": &"MeterLooks"},
	"queasy": {"name": "Queasy", "icon": "res://assets/ui/stat_queasy.png", "meter": &"MeterQueasy"},
}
const HEADROOM := 5     # how far past the target the bar extends

@export_enum("taste", "looks", "queasy") var stat := "taste"

var _target := 1


func _ready() -> void:
	var info: Dictionary = STATS[stat]
	%Icon.texture = load(info["icon"])
	%Name.text = info["name"]
	%Bar.theme_type_variation = info["meter"]
	%Bar.resized.connect(_place_notch)


func set_values(value: int, target: int) -> void:
	_target = target
	%Bar.max_value = target + HEADROOM
	%Bar.value = clampi(value, 0, target + HEADROOM)
	%Value.text = "%d/%d" % [value, target]
	%Mark.modulate.a = 1.0 if value >= target else 0.0
	_place_notch()


func _place_notch() -> void:
	var bar: ProgressBar = %Bar
	var ratio := float(_target) / float(_target + HEADROOM)
	%Notch.position = Vector2(roundf(bar.size.x * ratio) - 2.0, 0.0)
	%Notch.size = Vector2(4.0, bar.size.y)
