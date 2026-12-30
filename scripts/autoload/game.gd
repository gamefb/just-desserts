extends Node
## Game state and flow.
##
## Screens read what they need from here and call the methods below to move
## the game along. main.gd listens for `screen_changed` and swaps the visible
## screen; the HUD listens for `hud_changed`.
##
## A run is DAYS days of CUSTOMERS_PER_DAY customers:
##   day_intro -> (customer -> kitchen -> result) x3 -> day_end -> ... -> ending

signal screen_changed(screen: String)
signal hud_changed

const Customers := preload("res://scripts/data/customers.gd")
const Ingredients := preload("res://scripts/data/ingredients.gd")
const Dishes := preload("res://scripts/data/dishes.gd")
const Lines := preload("res://scripts/data/lines.gd")
const Meal := preload("res://scripts/logic/meal.gd")

const DAYS := 5
const CUSTOMERS_PER_DAY := 3
const DAY_NAMES := ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday"]
const DAY_BUMP := [0, 0, 1, 1, 2]       # standards creep up as word gets around
const SUSPICION_MAX := 100
const NIGHTLY_COOLDOWN := 10
const CLEAN_IN_STOCK := 7
const DODGY_IN_STOCK := 5
const SAVE_PATH := "user://just_desserts.cfg"

var rng := RandomNumberGenerator.new()
var screen := "title"
var day := 0
var customer_index := 0
var score := 0
var suspicion := 0
var best_score := 0
var new_best := false
var busted := false
var schedule: Array = []                # schedule[day - 1][slot] -> customer
var stock: Array = []                   # ingredient ids delivered today
var customer: Dictionary = {}           # whoever is at the counter
var last_result: Dictionary = {}
var day_log: Array = []                 # today's results, in order
var stats: Dictionary = {}              # outcome -> count for the whole run
var cooldown_from := 0                  # suspicion before tonight's cooldown


func _ready() -> void:
	rng.randomize()
	_load_best()


# ---------------------------------------------------------------- flow

## Starts a fresh week. Pass a seed to get the same week every time.
func new_run(run_seed: int = -1) -> void:
	if run_seed >= 0:
		rng.seed = run_seed
	score = 0
	suspicion = 0
	busted = false
	new_best = false
	last_result = {}
	stats = {
		"revenge": 0, "escaped": 0, "karma": 0, "guilt": 0,
		"rejected": 0, "passed": 0, "written_up": 0,
	}
	schedule = _build_schedule()
	start_day(1)


func start_day(number: int) -> void:
	day = number
	customer_index = 0
	day_log = []
	customer = {}
	stock = _roll_stock(schedule[day - 1])
	hud_changed.emit()
	_go("day_intro")


func open_diner() -> void:
	customer = schedule[day - 1][0]
	hud_changed.emit()
	_go("customer")


func go_to_kitchen() -> void:
	_go("kitchen")


## Serves the current customer and moves to the result screen. Score and
## suspicion change here, but the HUD waits for `reveal_result()` so the
## result screen can build some suspense first.
func serve(ids: Array) -> void:
	var result := Meal.judge(customer, ids)
	result["customer"] = customer
	result["suspicion_before"] = suspicion
	score = maxi(0, score + int(result["points"]))
	suspicion = clampi(suspicion + int(result["heat"]), 0, SUSPICION_MAX)
	result["suspicion_after"] = suspicion
	result["narration"] = _fill(_pick(Lines.NARRATION[_narration_key(result)]), result)
	result["review"] = _fill(_pick(Lines.REVIEWS[result["outcome"]]), result)
	stats[result["outcome"]] += 1
	last_result = result
	day_log.append(result)
	_go("result")


func reveal_result() -> void:
	hud_changed.emit()


func after_result() -> void:
	hud_changed.emit()
	if suspicion >= SUSPICION_MAX:
		busted = true
		_finish()
	elif customer_index + 1 < CUSTOMERS_PER_DAY:
		customer_index += 1
		customer = schedule[day - 1][customer_index]
		hud_changed.emit()
		_go("customer")
	else:
		cooldown_from = suspicion
		suspicion = maxi(0, suspicion - NIGHTLY_COOLDOWN)
		_go("day_end")


func after_day_end() -> void:
	hud_changed.emit()
	if day >= DAYS:
		_finish()
	else:
		start_day(day + 1)


func to_title() -> void:
	_go("title")


func day_name() -> String:
	return DAY_NAMES[clampi(day - 1, 0, DAY_NAMES.size() - 1)]


func _finish() -> void:
	if score > best_score:
		best_score = score
		new_best = true
		_save_best()
	_go("ending")


func _go(next: String) -> void:
	screen = next
	screen_changed.emit(next)


# ------------------------------------------------------------ the week

func _build_schedule() -> Array:
	var pools := {
		"rude": _shuffled(Customers.ids_of_kind("rude")),
		"nice": _shuffled(Customers.ids_of_kind("nice")),
		"inspector": _shuffled(Customers.ids_of_kind("inspector")),
	}
	# Monday is a gentle start: two grudges, one sweetheart, no inspectors.
	var kinds_by_day: Array = [["rude", "nice", "rude"]]
	var inspectors := rng.randi_range(1, 2)
	var rest: Array = []
	for i in 8:
		rest.append("rude")
	for i in inspectors:
		rest.append("inspector")
	for i in 4 - inspectors:
		rest.append("nice")
	# Every other day needs at least one grudge and at most one inspector.
	var fair := false
	while not fair:
		rest = _shuffled(rest)
		fair = true
		for d in DAYS - 1:
			var chunk := rest.slice(d * 3, d * 3 + 3)
			if chunk.count("rude") == 0 or chunk.count("inspector") > 1:
				fair = false
	for d in DAYS - 1:
		kinds_by_day.append(rest.slice(d * 3, d * 3 + 3))

	var week: Array = []
	for d in DAYS:
		var today: Array = []
		for kind: String in kinds_by_day[d]:
			var id: String = pools[kind].pop_back()
			today.append(_make_customer(id, d + 1))
		week.append(today)
	return week


## Turns a customer definition into tonight's version of them: picks their
## order, their craving and their weak spot, and raises their standards.
func _make_customer(id: String, day_number: int) -> Dictionary:
	var base: Dictionary = Customers.ALL[id]
	var c := base.duplicate(true)
	c["id"] = id
	c["weak"] = ""
	c["weak_clue"] = base.get("tell", "")
	var weak_options: Array = base["weak_options"]
	if not weak_options.is_empty():
		var weak: Array = weak_options[rng.randi() % weak_options.size()]
		c["weak"] = weak[0]
		c["weak_clue"] = weak[1]
	var crave_options: Array = base["crave_options"].filter(
		func(option: Array) -> bool: return option[0] != c["weak"])
	var crave: Array = crave_options[rng.randi() % crave_options.size()]
	c["crave"] = crave[0]
	c["crave_clue"] = crave[1]
	# Shuffled so "the second thing they say" is never a giveaway.
	c["clues"] = _shuffled([c["crave_clue"], c["weak_clue"]])
	var menu: Array = base["dishes"]
	if menu.is_empty():
		menu = Dishes.ALL.keys()
	c["dish"] = menu[rng.randi() % menu.size()]
	var bump: int = DAY_BUMP[day_number - 1]
	c["taste"] += bump
	c["looks"] += bump
	if c["kind"] == "rude":
		c["tough"] += bump
	return c


## Picks today's delivery, re-rolling until every customer is winnable.
func _roll_stock(customers: Array) -> Array:
	var clean := Ingredients.clean_ids()
	var dodgy := Ingredients.dodgy_ids()
	var picked: Array = []
	for attempt in 40:
		clean = _shuffled(clean)
		dodgy = _shuffled(dodgy)
		picked = clean.slice(0, CLEAN_IN_STOCK) + dodgy.slice(0, DODGY_IN_STOCK)
		var winnable := true
		for c: Dictionary in customers:
			if not Meal.can_satisfy(c, picked):
				winnable = false
				break
		if winnable:
			break
	return picked


# ------------------------------------------------------------- helpers

func _shuffled(items: Array) -> Array:
	var out := items.duplicate()
	for i in range(out.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var swap: Variant = out[i]
		out[i] = out[j]
		out[j] = swap
	return out


func _pick(lines: Array) -> String:
	return lines[rng.randi() % lines.size()]


func _narration_key(result: Dictionary) -> String:
	var dodgy: bool = result["tally"]["sus"] > 0
	match result["outcome"]:
		"revenge":
			return "revenge_%d" % result["tier"]
		"rejected":
			return "rejected_dodgy" if dodgy else "rejected"
		"written_up":
			return "written_up" if dodgy else "written_up_clean"
	return result["outcome"]


func _fill(text: String, result: Dictionary) -> String:
	var c: Dictionary = result["customer"]
	var dodgiest: String = result["tally"]["dodgiest"]
	var ingredient := "food"
	if dodgiest != "":
		ingredient = String(Ingredients.ALL[dodgiest]["name"]).to_lower()
	return text.format({
		"dish": String(Dishes.ALL[c["dish"]]["name"]).to_lower(),
		"name": c["name"],
		"ingredient": ingredient,
	})


func _load_best() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		best_score = int(cfg.get_value("records", "best_score", 0))


func _save_best() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("records", "best_score", best_score)
	cfg.save(SAVE_PATH)
