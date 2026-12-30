extends Control
## The moment of truth. Reveals the verdict one beat at a time: taste, looks,
## the first bite, the stomach, the review, and what it did to your score.
## The button skips to the end, then moves on.

const Customers := preload("res://scripts/data/customers.gd")
const Dishes := preload("res://scripts/data/dishes.gd")
const Ingredients := preload("res://scripts/data/ingredients.gd")
const Lines := preload("res://scripts/data/lines.gd")
const Meal := preload("res://scripts/logic/meal.gd")

const STAR_FULL := preload("res://assets/ui/star_full.png")
const BEAT := 0.55                              # seconds between reveals
const GOOD := Color("3b8046")
const BAD := Color("96283a")
const GOOD_OUTCOMES := ["revenge", "karma", "passed"]

var _r: Dictionary                              # the result being shown
var _c: Dictionary                              # the customer
var _steps: Array[Callable] = []
var _next_step := 0
var _tween: Tween
var _fast := false                              # skipping: no sounds until the end
var _done := false


func _ready() -> void:
	_r = Game.last_result
	_c = _r["customer"]
	var t: Dictionary = _r["tally"]

	%Portrait.texture = _face("idle")
	%Name.text = _c["name"]
	%Mood.text = "takes a long look..."
	%Dish.texture = load(Dishes.icon_path(_c["dish"]))
	var names := PackedStringArray()
	for id: String in _r["ids"]:
		var icon := TextureRect.new()
		icon.custom_minimum_size = Vector2(48, 48)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		icon.texture = load(Ingredients.icon_path(id))
		%Icons.add_child(icon)
		names.append(Ingredients.ALL[id]["name"])
	%ServedText.text = "%s with %s" % [Dishes.ALL[_c["dish"]]["name"], ", ".join(names)]

	# --- fill in every row now, hide it, and let the steps reveal it ---
	var taste_note := ""
	if t["crave_hits"] > 0:
		taste_note = "Craving: +%d for %s" % [
			t["crave_hits"] * Meal.CRAVING_TASTE, Ingredients.tag_name(_c["crave"]).to_lower()]
	%TasteRow.setup("res://assets/ui/stat_taste.png",
		"Taste %d (needs %d)" % [t["taste"], _c["taste"]], taste_note, 1 if _r["taste_ok"] else -1)
	%LooksRow.setup("res://assets/ui/stat_looks.png",
		"Looks %d (needs %d)" % [t["looks"], _c["looks"]], "", 1 if _r["looks_ok"] else -1)
	if _r["eaten"]:
		var queasy_note := ""
		if t["weak_hits"] > 0:
			queasy_note = "Weak spot: +%d for %s" % [
				t["weak_hits"] * Meal.WEAKNESS_QUEASY, Ingredients.tag_name(_c["weak"]).to_lower()]
		# A check means "what you wanted": sick for a grudge, fine for anyone else.
		var wanted_sick: bool = _c["kind"] == "rude"
		%QueasyRow.setup("res://assets/ui/stat_queasy.png",
			"Queasy %d (sick at %d)" % [t["queasy"], _c["tough"]], queasy_note,
			1 if _r["sick"] == wanted_sick else -1)
	else:
		%QueasyRow.setup("res://assets/ui/stat_queasy.png", "Queasy: not a bite eaten", "", 0)

	%Narration.text = _r["narration"]
	%ReviewText.text = "\"%s\"" % _r["review"]
	%Byline.text = "%s's review" % _c["name"]
	var points: int = _r["points"]
	%Points.text = "%s pettiness" % _signed(points)
	if points != 0:
		%Points.add_theme_color_override("font_color", GOOD if points > 0 else BAD)
	var heat: int = _r["suspicion_after"] - _r["suspicion_before"]
	%Heat.text = "%s%% suspicion" % _signed(heat)
	%Heat.add_theme_color_override("font_color", BAD if heat > 0 else GOOD)

	for node: Control in [%TasteRow, %LooksRow, %QueasyRow, %Narration, %Review, %Deltas]:
		node.modulate.a = 0.0
	%NextButton.pressed.connect(_on_next_pressed)

	_steps = [_show_taste, _show_looks, _first_bite, _show_queasy]
	if _r["eaten"]:
		_steps.append(_stomach)
	_steps.append_array([_show_outcome, _show_review, _show_deltas])
	_tween = create_tween()
	for i in _steps.size():
		_tween.tween_interval(BEAT if i > 0 else 0.7)
		_tween.tween_callback(_advance)


func _advance() -> void:
	if _next_step >= _steps.size():
		return
	_steps[_next_step].call()
	_next_step += 1
	if _next_step >= _steps.size():
		_finish()


func _on_next_pressed() -> void:
	if _done:
		Game.after_result()
		return
	_fast = true
	_tween.kill()
	while not _done:
		_advance()


func _finish() -> void:
	_done = true
	Game.reveal_result()
	if Game.suspicion >= Game.SUSPICION_MAX:
		%NextButton.text = "Uh oh..."
		%NextButton.theme_type_variation = &"RedButton"
		Sfx.play("alarm")
	elif Game.customer_index + 1 < Game.CUSTOMERS_PER_DAY:
		%NextButton.text = "Next customer"
	else:
		%NextButton.text = "Close up"


# ------------------------------------------------------------- the beats

func _show_taste() -> void:
	_pop(%TasteRow)
	_sound("star" if _r["taste_ok"] else "deny")


func _show_looks() -> void:
	_pop(%LooksRow)
	_sound("star" if _r["looks_ok"] else "deny", 1.12)


func _first_bite() -> void:
	if _r["eaten"]:
		%Portrait.texture = _face("yum")
		%Mood.text = "digs in..."
		_sound("yum")
	else:
		%Portrait.texture = _face("angry")
		%Mood.text = "pushes the plate away"
		_sound("fail")
	_bounce(%Portrait)


func _show_queasy() -> void:
	_pop(%QueasyRow)
	_sound("tick")


func _stomach() -> void:
	if _r["sick"]:
		%Portrait.texture = _face("sick")
		%Mood.text = "does not feel so good"
		_sound("gurgle")
		_wobble(%Portrait)
	else:
		%Mood.text = "feels great"


func _show_outcome() -> void:
	var outcome: String = _r["outcome"]
	var title: String = Lines.OUTCOME_TITLES[outcome]
	if outcome == "revenge":
		title = "%s: %s" % [title, Lines.TIER_NAMES[_r["tier"]]]
		%Mood.text = String(Lines.TIER_NAMES[_r["tier"]]).capitalize()
	%Outcome.text = title
	%Outcome.add_theme_color_override("font_color", GOOD if outcome in GOOD_OUTCOMES else BAD)
	_pop(%Narration)
	match outcome:
		"revenge":
			_sound("revenge")
		"karma", "passed":
			_sound("karma")
		"written_up":
			_sound("stamp")
		"guilt", "escaped":
			_sound("fail")


func _show_review() -> void:
	var stars := %Stars.get_children()
	for i in stars.size():
		if i < int(_r["stars"]):
			(stars[i] as TextureRect).texture = STAR_FULL
	_pop(%Review)
	_sound("star", 1.3)


func _show_deltas() -> void:
	_pop(%Deltas)
	# The one sound you still get when skipping, so the ending has some weight.
	if _fast:
		Sfx.play("revenge" if _r["outcome"] in GOOD_OUTCOMES else "fail")


# -------------------------------------------------------------- helpers

func _face(expression: String) -> Texture2D:
	return load(Customers.portrait_path(_c["id"], expression))


func _sound(sound: String, pitch: float = 1.0) -> void:
	if not _fast:
		Sfx.play(sound, pitch)


func _pop(node: Control) -> void:
	if _fast:
		node.modulate.a = 1.0
		return
	create_tween().tween_property(node, "modulate:a", 1.0, 0.2)


func _bounce(node: Control) -> void:
	if _fast:
		return
	node.pivot_offset = node.size / 2.0
	var tween := create_tween()
	tween.tween_property(node, "scale", Vector2(1.06, 1.06), 0.08)
	tween.tween_property(node, "scale", Vector2.ONE, 0.12)


func _wobble(node: Control) -> void:
	if _fast:
		return
	node.pivot_offset = node.size / 2.0
	var tween := create_tween()
	for angle: float in [0.07, -0.07, 0.05, -0.05, 0.03, 0.0]:
		tween.tween_property(node, "rotation", angle, 0.09)


static func _signed(value: int) -> String:
	return "+%d" % value if value >= 0 else str(value)
