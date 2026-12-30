extends Control
## The kitchen: order ticket on the left, pantry in the middle, plate on the
## right. Pick up to four toppings and serve.
##
## The meters only show what the chef can know for sure. Cravings (+2 Taste)
## and weak spots (+3 Queasy) come from reading the customer, so they are
## left for the player to work out and only revealed on the result screen.

const Customers := preload("res://scripts/data/customers.gd")
const Dishes := preload("res://scripts/data/dishes.gd")
const Ingredients := preload("res://scripts/data/ingredients.gd")
const Meal := preload("res://scripts/logic/meal.gd")
const Card := preload("res://scenes/ui/ingredient_card.tscn")

var _selected: Array = []           # ingredient ids, in the order they were added
var _cards: Dictionary = {}         # ingredient id -> card button


func _ready() -> void:
	var c: Dictionary = Game.customer
	var dish: Dictionary = Dishes.ALL[c["dish"]]

	# --- order ticket ---
	var nice: bool = c["kind"] == "nice"
	%MiniPortrait.texture = load(Customers.portrait_path(c["id"], "idle"))
	%TicketName.text = c["name"]
	%TicketTitle.text = c["title"]
	%GrudgeTag.theme_type_variation = &"PillQueasy" if nice else &"PillTaste"
	%GrudgeTag.get_node("Text").text = "REGULAR" if nice else "GRUDGE"
	%Grudge.text = c["grudge"]
	%DishIcon.texture = load(Dishes.icon_path(c["dish"]))
	%DishName.text = dish["name"]
	%DishPerk.text = "%s toppings: +1 Taste" % Ingredients.tag_name(dish["tag"])
	%NeedTaste.setup("res://assets/ui/stat_taste.png", "Taste %d+" % c["taste"])
	%NeedLooks.setup("res://assets/ui/stat_looks.png", "Looks %d+" % c["looks"])
	%NeedTough.setup("res://assets/ui/stat_queasy.png", "Sick at Queasy %d+" % c["tough"])
	%Clue1.text = "\"%s\"" % c["clues"][0]
	%Clue2.text = "\"%s\"" % c["clues"][1]

	# --- pantry ---
	for id: String in Game.stock:
		var card := Card.instantiate()
		%Grid.add_child(card)
		card.setup(id)
		card.toggled.connect(_on_card_toggled.bind(id))
		card.inspected.connect(_show_info)
		_cards[id] = card

	# --- plate ---
	%PlateDish.texture = load(Dishes.icon_path(c["dish"]))
	for slot: Button in %Slots.get_children():
		slot.pressed.connect(_on_slot_pressed.bind(slot.get_index()))
	%ServeButton.pressed.connect(_serve)
	%ClearButton.pressed.connect(_clear)
	_show_info("")
	_refresh()


func _on_card_toggled(on: bool, id: String) -> void:
	if on:
		if _selected.size() >= Meal.MAX_INGREDIENTS:
			_cards[id].set_pressed_no_signal(false)
			Sfx.play("deny")
			_nudge(%Slots)
			return
		_selected.append(id)
		Sfx.play("add", 1.0 + 0.08 * _selected.size())
	else:
		_selected.erase(id)
		Sfx.play("remove")
	_refresh()


func _on_slot_pressed(index: int) -> void:
	if index >= _selected.size():
		return
	var id: String = _selected[index]
	_selected.remove_at(index)
	_cards[id].set_pressed_no_signal(false)
	Sfx.play("remove")
	_refresh()


func _clear() -> void:
	for id: String in _selected:
		_cards[id].set_pressed_no_signal(false)
	_selected.clear()
	_refresh()


func _serve() -> void:
	if _selected.is_empty():
		return
	Sfx.play("serve")
	Game.serve(_selected)


func _refresh() -> void:
	var c: Dictionary = Game.customer
	var slots := %Slots.get_children()
	for i in slots.size():
		slots[i].set_ingredient(_selected[i] if i < _selected.size() else "")

	# Only what the chef can see: no craving or weak-spot bonuses.
	var t := Meal.tally(c, _selected, false)
	%TasteMeter.set_values(t["taste"], c["taste"])
	%LooksMeter.set_values(t["looks"], c["looks"])
	%QueasyMeter.set_values(t["queasy"], c["tough"])
	var sus: int = t["sus"]
	if sus == 0:
		%SusLabel.text = "Sus 0: squeaky clean"
	elif sus <= 2:
		%SusLabel.text = "Sus %d: a little funky" % sus
	elif sus <= 5:
		%SusLabel.text = "Sus %d: raised eyebrows" % sus
	else:
		%SusLabel.text = "Sus %d: call a lawyer" % sus
	%Count.text = "%d of %d toppings" % [_selected.size(), Meal.MAX_INGREDIENTS]
	%ServeButton.disabled = _selected.is_empty()
	%ClearButton.disabled = _selected.is_empty()


func _show_info(id: String) -> void:
	if id == "":
		%InfoIcon.texture = null
		%InfoName.text = "Pick your toppings"
		%InfoTagIcon.visible = false
		%InfoTag.text = ""
		%InfoBlurb.text = "Point at a topping to inspect it. Click to add it to the plate."
		%InfoStats.text = ""
		return
	var ing: Dictionary = Ingredients.ALL[id]
	var tag: String = ing["tag"]
	%InfoIcon.texture = load(Ingredients.icon_path(id))
	%InfoName.text = ing["name"]
	%InfoTagIcon.visible = tag != ""
	if tag != "":
		%InfoTagIcon.texture = load(Ingredients.tag_icon_path(tag))
	%InfoTag.text = Ingredients.tag_name(tag)
	%InfoBlurb.text = ing["blurb"]
	var parts := PackedStringArray([
		"Taste %s" % _signed(ing["taste"]),
		"Looks %s" % _signed(ing["looks"]),
	])
	if Ingredients.is_dodgy(id):
		parts.append("Queasy %s" % _signed(ing["queasy"]))
		parts.append("Sus %s" % _signed(ing["sus"]))
	%InfoStats.text = "   ".join(parts)


func _nudge(node: Control) -> void:
	var tween := create_tween()
	var home := node.position.x
	tween.tween_property(node, "position:x", home + 6.0, 0.04)
	tween.tween_property(node, "position:x", home - 6.0, 0.08)
	tween.tween_property(node, "position:x", home, 0.04)


static func _signed(value: int) -> String:
	return "+%d" % value if value > 0 else str(value)
