extends Control
## End of the run: either you made it to Friday night, or the health
## department made it to you.

const Lines := preload("res://scripts/data/lines.gd")
const Customers := preload("res://scripts/data/customers.gd")

const STAT_LABELS := [
	["revenge", "Grudges settled"],
	["escaped", "Grudges who got away"],
	["karma", "Nice folks fed properly"],
	["guilt", "Nice folks you made sick"],
	["passed", "Inspections passed"],
	["written_up", "Inspections failed"],
	["rejected", "Plates sent back"],
]


func _ready() -> void:
	var rank := Lines.rank_for(Game.score)
	if Game.busted:
		%Banner.text = "SHUT DOWN!"
		%Banner.add_theme_color_override("font_color", Color("96283a"))
		%Blurb.text = "%s Closed for good on %s." % [
			Lines.BUSTED_LINES[Game.rng.randi() % Lines.BUSTED_LINES.size()], Game.day_name()]
		%Picture.texture = load(Customers.portrait_path("norm", "angry"))
		%Picture.custom_minimum_size = Vector2(256, 256)
		Sfx.play("stamp")
	else:
		%Banner.text = "WEEK SURVIVED"
		%Blurb.text = "Friday night. The diner is still open, the reviews are glowing, and nobody suspects a thing."
		Sfx.play("win")
	%Score.text = "%d pettiness" % Game.score
	if Game.new_best:
		%Score.text += "  (new best!)"
	%Rank.text = rank[1]
	%RankBlurb.text = rank[2]

	for entry: Array in STAT_LABELS:
		var count: int = Game.stats.get(entry[0], 0)
		if count == 0:
			continue
		var name_label := Label.new()
		name_label.text = entry[1]
		name_label.theme_type_variation = &"Small"
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var value_label := Label.new()
		value_label.text = str(count)
		value_label.theme_type_variation = &"SmallBold"
		%Stats.add_child(name_label)
		%Stats.add_child(value_label)

	%AgainButton.pressed.connect(Game.new_run)
	%TitleButton.pressed.connect(Game.to_title)
