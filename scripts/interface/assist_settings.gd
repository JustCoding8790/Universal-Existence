extends Panel
@onready var assist_settings: Panel = $"."
@onready var features_button: Button = $"../Settings/RightMarginContainer/VBoxContainer/GameplayVBox/Features"

@onready var game_speed_slider: HSlider = $ControllerContainer/HBoxContainer/VBoxContainer/GameSpeedVBox/GameSpeedSlider
@onready var speedrun_button: Button = $ControllerContainer/HBoxContainer/VBoxContainer/SpeedrunningVBox/Speedrun
@onready var training_button: Button = $ControllerContainer/HBoxContainer/VBoxContainer/TrainingVBox/Training
@onready var adaptive_button: Button = $ControllerContainer/HBoxContainer/VBoxContainer2/AdaptiveVBox/Adaptive
@onready var voicelines_button: Button = $ControllerContainer/HBoxContainer/VBoxContainer2/VoicelinesVBox/Voicelines
@onready var back_button: Button = $Back
@onready var settings_exit: Button = $"../Settings/Exit"
@onready var assist_settings_player: AnimationPlayer = $AssistSettingsPlayer
@onready var controller_button: Button = $"../Settings/RightMarginContainer/VBoxContainer/GameplayVBox/Controller"

# --------------------
# ASSIST FEATURES
# --------------------

func _on_game_speed_slider_value_changed(value: float) -> void:
	Engine.time_scale = value

func _on_speedrun_pressed() -> void:
	if Global.speedrun_timer_on:
		speedrun_button.text = "Speedrun Timer - OFF"
	else:
		speedrun_button.text = "Speedrun Timer - ON"
	# speedrun_panel.visible = Global.speedrun_timer_on
	Global.speedrun_timer_on = not Global.speedrun_timer_on

func _on_training_pressed() -> void:
	if Global.training:
		training_button.text = "Training Mode - OFF"
	else:
		training_button.text = "Training Mode - ON"
	Global.training = not Global.training

func _on_adaptive_pressed() -> void:
	if Global.adaptive_dfficulty:
		adaptive_button.text = "Adaptive Difficulty - OFF"
	else:
		adaptive_button.text = "Adaptive Difficulty - ON"
	Global.adaptive_dfficulty = not Global.adaptive_dfficulty

func _on_voicelines_pressed() -> void:
	if Global.voicelines_activated:
		voicelines_button.text = "Voicelines - OFF"
	else:
		voicelines_button.text = "Voicelines - ON"
	Global.voicelines_activated = not Global.voicelines_activated

# --------------------
# OPEN/CLOSE
# --------------------

func assist_open() -> void:
	controller_button.disabled = true
	settings_exit.disabled = true
	assist_settings.visible = true
	game_speed_slider.grab_focus()
	game_speed_slider.value = Engine.time_scale
	if Global.speedrun_timer_on:
		speedrun_button.text = "Speedrun Timers - ON"
	else:
		speedrun_button.text = "Speedrun Timers - OFF"
	if Global.training:
		training_button.text = "Training Mode - ON"
	else:
		training_button.text = "Training Mode - OFF"
	if Global.adaptive_dfficulty:
		adaptive_button.text = "Adaptive Difficulty - ON"
	else:
		adaptive_button.text = "Adaptive Difficulty - OFF"
	if Global.voicelines_activated:
		voicelines_button.text = "Voicelines - ON"
	else:
		voicelines_button.text = "Voicelines - OFF"
	assist_settings_player.play("open")
	await assist_settings_player.animation_finished
	back_button.disabled = false

func _on_assist_back_pressed() -> void:
	back_button.disabled = true
	features_button.grab_focus()
	assist_settings_player.play("close")
	await assist_settings_player.animation_finished
	assist_settings.visible = false
	settings_exit.disabled = false
	controller_button.disabled = false
