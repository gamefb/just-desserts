extends PanelContainer
## One customer's line in the end-of-day summary.

const Customers := preload("res://scripts/data/customers.gd")
const Lines := preload("res://scripts/data/lines.gd")
const GOOD := Color("3b8046")
const BAD := Color("96283a")
const FACES := {
	"revenge": "sick", "guilt": "sick", "rejected": "angry", "written_up": "angry",
	"escaped": "yum", "karma": "yum", "passed": "idle",
}


func setup(result: Dictionary) -> void:
	var c: Dictionary = result["customer"]
	var outcome: String = result["outcome"]
	%Face.texture = load(Customers.portrait_path(c["id"], FACES[outcome]))
	%Name.text = "%s, %s" % [c["name"], c["title"]]
	var text := String(Lines.OUTCOME_TITLES[outcome]).capitalize()
	if outcome == "revenge":
		text += ": %s" % String(Lines.TIER_NAMES[result["tier"]]).to_lower()
	%Outcome.text = text
	var good := outcome in ["revenge", "karma", "passed"]
	%Outcome.add_theme_color_override("font_color", GOOD if good else BAD)
	var points: int = result["points"]
	%Points.text = ("+%d" % points) if points >= 0 else str(points)
	%Points.add_theme_color_override("font_color", BAD if points < 0 else GOOD)
	var heat: int = result["suspicion_after"] - result["suspicion_before"]
	%Heat.text = "%s%% suspicion" % (("+%d" % heat) if heat >= 0 else str(heat))
	%Heat.add_theme_color_override("font_color", BAD if heat > 0 else GOOD)
