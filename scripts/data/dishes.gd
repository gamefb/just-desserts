extends RefCounted
## The menu. Every dish starts with a little taste and looks of its own, and
## each one flatters a flavour family: toppings with a matching tag get +1 Taste.

const ALL := {
	"burger": {"name": "Burger", "taste": 3, "looks": 2, "tag": "greasy",
		"order": "I'll have the burger."},
	"pasta": {"name": "Pasta", "taste": 2, "looks": 3, "tag": "dairy",
		"order": "I'll have the pasta."},
	"taco": {"name": "Taco", "taste": 3, "looks": 2, "tag": "spicy",
		"order": "Give me the taco."},
	"chowder": {"name": "Chowder", "taste": 2, "looks": 3, "tag": "seafood",
		"order": "I'll take the chowder."},
	"sundae": {"name": "Sundae", "taste": 2, "looks": 3, "tag": "sugary",
		"order": "I want the sundae."},
}


static func icon_path(id: String) -> String:
	return "res://assets/dishes/%s.png" % id
