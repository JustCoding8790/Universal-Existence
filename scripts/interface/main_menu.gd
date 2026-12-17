extends Control
@onready var fade: ColorRect = $MainMenuFade
@onready var settings_menu: Panel = $Settings
@onready var stars_bg: TextureRect = $StarsBackground

@onready var start_game_button: Button = $MarginContainer/VBoxContainer2/MarginContainer/VBoxContainer/StartGameButton
@onready var settings_menu_button: Button = $MarginContainer/VBoxContainer2/MarginContainer/VBoxContainer/SettingsMenuButton
@onready var quit_button: Button = $MarginContainer/VBoxContainer2/MarginContainer/VBoxContainer/QuitButton

signal game_start

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_start_game_button_pressed() -> void:
	start_game_button.disabled = true
	settings_menu_button.disabled = true
	quit_button.disabled = true
	fade.visible = true
	await _fade(1.0, stars_bg, 0.25)
	game_start.emit()
	await _fade(0.0, self, 0.5)
	queue_free()

func _on_settings_menu_button_pressed() -> void:
	start_game_button.disabled = true
	settings_menu_button.disabled = true
	quit_button.disabled = true
	settings_menu.open()

func _on_quit_button_pressed() -> void:
	start_game_button.disabled = true
	settings_menu_button.disabled = true
	quit_button.disabled = true
	fade.visible = true
	await _fade(1.0, fade, 0.5)
	get_tree().quit()

# --------------------
# FADE
# --------------------

func _fade(to_alpha: float, object, time) -> void:
	var tween := create_tween()
	tween.tween_property(object, "modulate:a", to_alpha, time)
	await tween.finished
