extends RefCounted
## Everything in the pantry.
##
## taste / looks : what the topping adds to the dish (can be negative).
## queasy        : how hard it hits the customer's stomach.
## sus           : how suspicious it is if anyone looks closely.
## tag           : flavour family. Dishes, cravings and weak spots all key off it.
##
## To add an ingredient: add an entry here and drop a 16x16 PNG with the same
## name into res://assets/ingredients/.

const TAGS := {
	"dairy": {"name": "Dairy", "color": Color("4a7fd0")},
	"spicy": {"name": "Spicy", "color": Color("d8433b")},
	"seafood": {"name": "Seafood", "color": Color("2fa39a")},
	"greasy": {"name": "Greasy", "color": Color("f08a3c")},
	"sugary": {"name": "Sugary", "color": Color("f08fa8")},
}

const ALL := {
	# ---- the clean shelf -------------------------------------------------
	"cheddar": {"name": "Cheddar", "taste": 3, "looks": 1, "queasy": 0, "sus": 0, "tag": "dairy",
		"blurb": "Sharp, honest, completely innocent."},
	"cream": {"name": "Cream Sauce", "taste": 2, "looks": 2, "queasy": 0, "sus": 0, "tag": "dairy",
		"blurb": "Silky. Hides a multitude of sins."},
	"chili": {"name": "Chili Peppers", "taste": 2, "looks": 2, "queasy": 0, "sus": 0, "tag": "spicy",
		"blurb": "Pretty, red, and a little bit mean."},
	"hot_sauce": {"name": "Hot Sauce", "taste": 3, "looks": 0, "queasy": 0, "sus": 0, "tag": "spicy",
		"blurb": "Three drops is a meal. Four is a dare."},
	"shrimp": {"name": "Shrimp", "taste": 3, "looks": 1, "queasy": 0, "sus": 0, "tag": "seafood",
		"blurb": "Fresh this morning. Scout's honor."},
	"salmon": {"name": "Smoked Salmon", "taste": 2, "looks": 3, "queasy": 0, "sus": 0, "tag": "seafood",
		"blurb": "Fancy fish for fancy people."},
	"bacon": {"name": "Bacon", "taste": 4, "looks": 0, "queasy": 0, "sus": 0, "tag": "greasy",
		"blurb": "Makes everything better. Legally."},
	"onion_rings": {"name": "Onion Rings", "taste": 2, "looks": 2, "queasy": 0, "sus": 0, "tag": "greasy",
		"blurb": "Golden hoops of joy."},
	"sprinkles": {"name": "Sprinkles", "taste": 1, "looks": 3, "queasy": 0, "sus": 0, "tag": "sugary",
		"blurb": "Tiny rainbow lies."},
	"caramel": {"name": "Caramel", "taste": 3, "looks": 1, "queasy": 0, "sus": 0, "tag": "sugary",
		"blurb": "Liquid gold, minus the gold."},
	"parsley": {"name": "Parsley", "taste": 1, "looks": 3, "queasy": 0, "sus": 0, "tag": "",
		"blurb": "The universal 'looks fancy' button."},
	"gold_leaf": {"name": "Edible Gold", "taste": 0, "looks": 4, "queasy": 0, "sus": 0, "tag": "",
		"blurb": "Tastes like nothing. Looks like money."},
	"truffle_oil": {"name": "Truffle Oil", "taste": 4, "looks": 0, "queasy": 0, "sus": 0, "tag": "",
		"blurb": "One drizzle and it's suddenly 'cuisine'."},
	# ---- the dodgy shelf -------------------------------------------------
	"ancient_mayo": {"name": "Ancient Mayo", "taste": 1, "looks": 1, "queasy": 3, "sus": 2, "tag": "greasy",
		"blurb": "Best before: a different decade."},
	"gas_sushi": {"name": "Gas Station Sushi", "taste": 2, "looks": 2, "queasy": 4, "sus": 3, "tag": "seafood",
		"blurb": "Pump 4's finest. The fly is free."},
	"floor_bacon": {"name": "Floor Bacon", "taste": 3, "looks": -1, "queasy": 2, "sus": 2, "tag": "greasy",
		"blurb": "Five-second rule. Give or take a day."},
	"mystery_meat": {"name": "Mystery Meat", "taste": 2, "looks": -2, "queasy": 4, "sus": 2, "tag": "",
		"blurb": "Don't ask. It doesn't know either."},
	"sock_cheese": {"name": "Sock Cheese", "taste": -1, "looks": 1, "queasy": 4, "sus": 2, "tag": "dairy",
		"blurb": "Aged eighteen months in a gym bag."},
	"swamp_sauce": {"name": "Swamp Sauce", "taste": -2, "looks": -1, "queasy": 6, "sus": 3, "tag": "spicy",
		"blurb": "It bubbles. Nobody turned on the heat."},
	"oysters": {"name": "Lukewarm Oysters", "taste": 1, "looks": 2, "queasy": 5, "sus": 4, "tag": "seafood",
		"blurb": "Sunbathing on the counter since Tuesday."},
	"old_whip": {"name": "Expired Whip", "taste": 2, "looks": 3, "queasy": 2, "sus": 1, "tag": "sugary",
		"blurb": "Still fluffy. Suspiciously tangy."},
	"dented_chili": {"name": "Dented-Can Chili", "taste": 2, "looks": 0, "queasy": 3, "sus": 2, "tag": "spicy",
		"blurb": "The dent adds character. And pressure."},
	"lint_sprinkles": {"name": "Lint Sprinkles", "taste": 0, "looks": 2, "queasy": 2, "sus": 1, "tag": "sugary",
		"blurb": "Harvested from the dryer. Very colorful."},
	"fridge_yogurt": {"name": "Fridge-Back Yogurt", "taste": 1, "looks": 1, "queasy": 3, "sus": 1, "tag": "dairy",
		"blurb": "Found behind the pickles. It has opinions."},
	"buffet_leftovers": {"name": "Buffet Leftovers", "taste": 2, "looks": -1, "queasy": 3, "sus": 1, "tag": "",
		"blurb": "Day three under the heat lamp."},
}


static func is_dodgy(id: String) -> bool:
	return ALL[id]["sus"] > 0


static func clean_ids() -> Array:
	return ALL.keys().filter(func(id: String) -> bool: return not is_dodgy(id))


static func dodgy_ids() -> Array:
	return ALL.keys().filter(func(id: String) -> bool: return is_dodgy(id))


static func icon_path(id: String) -> String:
	return "res://assets/ingredients/%s.png" % id


static func tag_name(tag: String) -> String:
	return TAGS[tag]["name"] if TAGS.has(tag) else "Plain"


static func tag_icon_path(tag: String) -> String:
	return "res://assets/ui/tag_%s.png" % tag
