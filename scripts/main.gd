extends Control
## The root scene: wallpaper, the HUD bar, and whichever screen is showing.
## Game (autoload) decides which screen comes next; this script swaps them
## with a quick fade and keeps the HUD in step.

const SCREENS := {
	"title": preload("res://scenes/screens/title_screen.tscn"),
	"day_intro": preload("res://scenes/screens/day_intro_screen.tscn"),
	"customer": preload("res://scenes/screens/customer_screen.tscn"),
	"kitchen": preload("res://scenes/screens/kitchen_screen.tscn"),
	"result": preload("res://scenes/screens/result_screen.tscn"),
	"day_end": preload("res://scenes/screens/day_end_screen.tscn"),
	"ending": preload("res://scenes/screens/ending_screen.tscn"),
}
const FADE_OUT := 0.12
const FADE_IN := 0.18
const HOT := 70                     # suspicion level where the HUD starts to worry
const COLOR_CALM := Color("fff8e7")
const COLOR_HOT := Color("f08fa8")

var current_screen: Control
var _fade_tween: Tween
var _bar_tween: Tween
var _quit_armed := false


func _ready() -> void:
	Game.screen_changed.connect(_on_screen_changed)
	Game.hud_changed.connect(_refresh_hud)
	%QuitRunButton.pressed.connect(_on_quit_run_pressed)
	_swap_to("title")
	_refresh_hud()


func _on_screen_changed(screen: String) -> void:
	if _fade_tween:
		_fade_tween.kill()
	%Fade.mouse_filter = Control.MOUSE_FILTER_STOP       # no clicks mid-fade
	_fade_tween = create_tween()
	_fade_tween.tween_property(%Fade, "color:a", 1.0, FADE_OUT)
	_fade_tween.tween_callback(_swap_to.bind(screen))
	_fade_tween.tween_property(%Fade, "color:a", 0.0, FADE_IN)
	_fade_tween.tween_callback(func() -> void: %Fade.mouse_filter = Control.MOUSE_FILTER_IGNORE)


func _swap_to(screen: String) -> void:
	if current_screen:
		current_screen.queue_free()
	current_screen = SCREENS[screen].instantiate()
	%Screens.add_child(current_screen)
	current_screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	%Hud.visible = screen != "title"
	_refresh_hud()


## The Menu button asks twice so a stray click can't throw the week away.
func _on_quit_run_pressed() -> void:
	if _quit_armed:
		_disarm_quit()
		Game.to_title()
		return
	_quit_armed = true
	%QuitRunButton.text = "Quit run?"
	get_tree().create_timer(2.5).timeout.connect(_disarm_quit)


func _disarm_quit() -> void:
	_quit_armed = false
	%QuitRunButton.text = "Menu"


## F11 toggles fullscreen.
func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key and key.pressed and not key.echo and key.keycode == KEY_F11:
		var fullscreen := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
		DisplayServer.window_set_mode(
			DisplayServer.WINDOW_MODE_WINDOWED if fullscreen else DisplayServer.WINDOW_MODE_FULLSCREEN)


func _refresh_hud() -> void:
	%DayLabel.text = Game.day_name().to_upper()
	if Game.customer.is_empty() or Game.screen in ["day_intro", "day_end", "ending"]:
		%CustomerLabel.text = "Day %d of %d" % [Game.day, Game.DAYS]
	else:
		%CustomerLabel.text = "Day %d of %d  -  Customer %d of %d" % [
			Game.day, Game.DAYS, Game.customer_index + 1, Game.CUSTOMERS_PER_DAY]
	%ScoreLabel.text = "Pettiness %d" % Game.score
	%SusValue.text = "%d%%" % Game.suspicion
	%SusValue.add_theme_color_override("font_color", COLOR_HOT if Game.suspicion >= HOT else COLOR_CALM)
	if _bar_tween:
		_bar_tween.kill()
	_bar_tween = create_tween()
	_bar_tween.tween_property(%SusBar, "value", float(Game.suspicion), 0.4).set_trans(Tween.TRANS_CUBIC)
