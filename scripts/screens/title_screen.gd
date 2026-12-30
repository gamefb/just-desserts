extends Control
## Title screen: new game, rules, sound toggle.

const RULES := """[color=#96283a]1. They come in. Some of them are rude. You remember.[/color]
Rude customers get the special. Nice ones deserve an honest meal.

[color=#96283a]2. Listen to what they say.[/color]
It hints at what they crave ([img=24x24]res://assets/ui/stat_taste.png[/img] +2 Taste per matching topping) and what their stomach can't handle ([img=24x24]res://assets/ui/stat_queasy.png[/img] +3 Queasy per matching topping, even clean ones).

[color=#96283a]3. Build the plate: up to 4 toppings.[/color]
[img=24x24]res://assets/ui/stat_taste.png[/img] Taste and [img=24x24]res://assets/ui/stat_looks.png[/img] Looks must meet their standards, or it gets sent back. Push [img=24x24]res://assets/ui/stat_queasy.png[/img] Queasy past their stomach and revenge is served. The better the food, the bigger the score.

[color=#96283a]4. Don't get caught.[/color]
Dodgy toppings raise [img=24x24]res://assets/ui/stat_sus.png[/img] Suspicion. Clean plates lower it. At 100% the health department shuts you down. And watch for inspectors in disguise: they act rude, but they only ever get a spotless plate.

[color=#96283a]Survive Monday to Friday. Be as petty as possible.[/color]"""

var _stink_tween: Tween


func _ready() -> void:
	%Rules.text = RULES
	%BestLabel.text = "Best week: %d pettiness" % Game.best_score
	%BestLabel.visible = Game.best_score > 0
	%SoundButton.text = "Sound: On" if Sfx.enabled else "Sound: Off"
	%QuitButton.visible = not OS.has_feature("web")
	%PlayButton.pressed.connect(Game.new_run)
	%HowButton.pressed.connect(func() -> void: %HowOverlay.visible = true)
	%CloseButton.pressed.connect(func() -> void: %HowOverlay.visible = false)
	%SoundButton.pressed.connect(_toggle_sound)
	%QuitButton.pressed.connect(get_tree().quit)
	# A lazy little waft above the sundae.
	_stink_tween = create_tween().set_loops()
	_stink_tween.tween_property(%Stink, "position:y", %Stink.position.y - 12.0, 0.9).set_trans(Tween.TRANS_SINE)
	_stink_tween.tween_property(%Stink, "position:y", %Stink.position.y, 0.9).set_trans(Tween.TRANS_SINE)


func _toggle_sound() -> void:
	%SoundButton.text = "Sound: On" if Sfx.toggle() else "Sound: Off"
