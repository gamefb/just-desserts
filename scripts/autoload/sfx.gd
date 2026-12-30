extends Node
## Sound effects. Call Sfx.play("serve") from anywhere.
##
## Every button in the game clicks automatically; put a button in the "quiet"
## group if it plays its own sound instead.

const SOUNDS := [
	"add", "alarm", "click", "day", "deny", "fail", "gurgle", "karma",
	"remove", "revenge", "serve", "stamp", "star", "tick", "win", "yum",
]

var enabled := true
var _players: Dictionary = {}


func _ready() -> void:
	for sound: String in SOUNDS:
		var player := AudioStreamPlayer.new()
		player.name = sound.capitalize()
		player.stream = load("res://assets/sfx/%s.wav" % sound)
		add_child(player)
		_players[sound] = player
	get_tree().node_added.connect(_on_node_added)


func play(sound: String, pitch: float = 1.0) -> void:
	if not enabled or not _players.has(sound):
		return
	var player: AudioStreamPlayer = _players[sound]
	player.pitch_scale = pitch
	player.play()


func toggle() -> bool:
	enabled = not enabled
	return enabled


func _on_node_added(node: Node) -> void:
	if node is BaseButton and not node.is_in_group("quiet"):
		(node as BaseButton).pressed.connect(play.bind("click"))
