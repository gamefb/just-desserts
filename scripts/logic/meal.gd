extends RefCounted
## The rules of the game as pure functions: no nodes, no state.
##
## A dish is the ordered base plus up to MAX_INGREDIENTS toppings.
##   Taste  = dish + toppings, +1 per topping matching the dish's flavour family,
##            +2 per topping the customer secretly craves.
##   Looks  = dish + toppings.
##   Queasy = toppings, +3 per topping that hits the customer's weak spot
##            (clean toppings included).
##   Sus    = how suspicious the toppings are.
## The customer eats it if Taste and Looks meet their standards, and gets sick
## if Queasy reaches their stomach strength.

const Ingredients := preload("res://scripts/data/ingredients.gd")
const Dishes := preload("res://scripts/data/dishes.gd")

const MAX_INGREDIENTS := 4
const DISH_MATCH_TASTE := 1
const CRAVING_TASTE := 2
const WEAKNESS_QUEASY := 3

const REVENGE_POINTS := [0, 100, 150, 200]
const FLAIR_POINTS := 10        # per point of Taste/Looks above their standards
const FLAIR_CAP := 5


## Adds up a plate. With [param include_hidden] off you get what the kitchen
## screen can honestly show: no craving or weak-spot bonuses.
static func tally(customer: Dictionary, ids: Array, include_hidden: bool) -> Dictionary:
	var dish: Dictionary = Dishes.ALL[customer["dish"]]
	var t := {
		"taste": int(dish["taste"]), "looks": int(dish["looks"]), "queasy": 0, "sus": 0,
		"dish_hits": 0, "crave_hits": 0, "weak_hits": 0, "dodgiest": "",
	}
	var worst_sus := 0
	for id: String in ids:
		var ing: Dictionary = Ingredients.ALL[id]
		var tag: String = ing["tag"]
		t["taste"] += int(ing["taste"])
		t["looks"] += int(ing["looks"])
		t["queasy"] += int(ing["queasy"])
		t["sus"] += int(ing["sus"])
		if int(ing["sus"]) > worst_sus:
			worst_sus = int(ing["sus"])
			t["dodgiest"] = id
		if tag == "":
			continue
		if tag == dish["tag"]:
			t["dish_hits"] += 1
		if include_hidden and tag == customer.get("crave", ""):
			t["crave_hits"] += 1
		if include_hidden and tag == customer.get("weak", ""):
			t["weak_hits"] += 1
	t["taste"] += t["dish_hits"] * DISH_MATCH_TASTE + t["crave_hits"] * CRAVING_TASTE
	t["queasy"] += t["weak_hits"] * WEAKNESS_QUEASY
	return t


## Serves the plate and returns everything the result screen needs.
static func judge(customer: Dictionary, ids: Array) -> Dictionary:
	var t := tally(customer, ids, true)
	var taste_ok: bool = t["taste"] >= customer["taste"]
	var looks_ok: bool = t["looks"] >= customer["looks"]
	var eaten := taste_ok and looks_ok
	var sick: bool = eaten and t["queasy"] >= customer["tough"]
	var surplus: int = maxi(0, t["taste"] - customer["taste"]) + maxi(0, t["looks"] - customer["looks"])
	var sus: int = t["sus"]

	var outcome := ""
	var points := 0
	var heat := 0           # change to the suspicion meter
	var tier := 0
	if not eaten:
		outcome = "rejected"
		heat = 3 + 2 * sus
	else:
		match customer["kind"]:
			"rude":
				if sick:
					outcome = "revenge"
					tier = 1
					if t["queasy"] >= customer["tough"] + 3:
						tier = 2
					if t["queasy"] >= customer["tough"] + 6:
						tier = 3
					points = REVENGE_POINTS[tier] + FLAIR_POINTS * mini(surplus, FLAIR_CAP)
					heat = maxi(2, 2 + 3 * sus - surplus) + 4 * (tier - 1)
				else:
					outcome = "escaped"
					points = 10
					heat = sus if sus > 0 else -5
			"nice":
				if sick:
					outcome = "guilt"
					points = -75
					heat = 10 + 3 * sus
				else:
					outcome = "karma"
					points = 60
					heat = sus if sus > 0 else -8
			"inspector":
				if sick or sus > 0:
					outcome = "written_up"
					points = -50
					heat = 30 + 3 * sus
				else:
					outcome = "passed"
					points = 80
					heat = -15

	var stars := 1
	if eaten:
		stars = clampi(3 + floori(surplus / 2.0), 3, 5)
		if outcome == "written_up":
			stars = 1

	return {
		"ids": ids.duplicate(), "tally": t,
		"taste_ok": taste_ok, "looks_ok": looks_ok, "eaten": eaten, "sick": sick,
		"surplus": surplus, "outcome": outcome, "tier": tier,
		"points": points, "heat": heat, "stars": stars,
	}


## What the player is trying to pull off with this customer.
static func is_goal(customer: Dictionary, result: Dictionary) -> bool:
	match customer["kind"]:
		"rude":
			return result["outcome"] == "revenge"
		"nice":
			return result["outcome"] == "karma" and result["tally"]["sus"] == 0
		_:
			return result["outcome"] == "passed"


## True if some plate from [param stock] achieves the goal for this customer.
## Used when the day's delivery is rolled so nobody is impossible.
static func can_satisfy(customer: Dictionary, stock: Array) -> bool:
	for plate: Array in _plates(stock):
		if is_goal(customer, judge(customer, plate)):
			return true
	return false


## Every plate of 1 to MAX_INGREDIENTS toppings that can be made from stock.
static func _plates(stock: Array) -> Array:
	var out: Array = []
	var n := stock.size()
	for a in n:
		out.append([stock[a]])
		for b in range(a + 1, n):
			out.append([stock[a], stock[b]])
			for c in range(b + 1, n):
				out.append([stock[a], stock[b], stock[c]])
				for d in range(c + 1, n):
					out.append([stock[a], stock[b], stock[c], stock[d]])
	return out
