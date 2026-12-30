extends Control
## Start of a day: what got delivered, and a note from the chef to himself.

const Lines := preload("res://scripts/data/lines.gd")
const StockTile := preload("res://scenes/ui/stock_tile.tscn")


func _ready() -> void:
	%DayName.text = Game.day_name().to_upper()
	%DaySub.text = "Day %d of %d" % [Game.day, Game.DAYS]
	%Tip.text = Lines.DAY_TIPS[clampi(Game.day - 1, 0, Lines.DAY_TIPS.size() - 1)]
	for id: String in Game.stock:
		var tile := StockTile.instantiate()
		%StockGrid.add_child(tile)
		tile.setup(id)
	%OpenButton.pressed.connect(Game.open_diner)
	Sfx.play("day")
