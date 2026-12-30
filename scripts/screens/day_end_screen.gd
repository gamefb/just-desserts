extends Control
## End of the day: who got what, and how much the heat cools off overnight.

const DayRow := preload("res://scenes/ui/day_row.tscn")


func _ready() -> void:
	%DayName.text = Game.day_name()
	var day_points := 0
	for result: Dictionary in Game.day_log:
		var row := DayRow.instantiate()
		%Rows.add_child(row)
		row.setup(result)
		day_points += int(result["points"])
	%Cooldown.text = "The heat dies down overnight: suspicion %d%% to %d%%" % [
		Game.cooldown_from, Game.suspicion]
	%Total.text = "Today: %s pettiness.  This week so far: %d." % [
		("+%d" % day_points) if day_points >= 0 else str(day_points), Game.score]
	%NextButton.text = "Final results" if Game.day >= Game.DAYS else "Next day"
	%NextButton.pressed.connect(Game.after_day_end)
