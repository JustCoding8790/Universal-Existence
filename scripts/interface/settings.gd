extends Panel
@onready var settings_menu: Panel = $"."
@onready var settings_player: AnimationPlayer = $SettingsPlayer

@onready var master_slider: HSlider = $LeftMarginContainer2/VBoxContainer/AudioVBox/MasterVBox/MasterSlider
@onready var music_slider: HSlider = $LeftMarginContainer2/VBoxContainer/AudioVBox/MusicVBox/MusicSlider
@onready var sound_slider: HSlider = $LeftMarginContainer2/VBoxContainer/AudioVBox/SoundVBox/SoundSlider
@onready var voice_slider: HSlider = $LeftMarginContainer2/VBoxContainer/AudioVBox/VoiceVBox/VoiceSlider
@onready var settings_exit: Button = $Exit2

@onready var controller_settings: Control = $ControllerSettings
@onready var assist_settings: Panel = $AssistSettings
@onready var credits: Panel = $Credits

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func settings_open() -> void:
	settings_menu.visible = true
	master_slider.grab_focus()
	master_slider.value = db_to_linear(AudioServer.get_bus_volume_db(0))
	music_slider.value = db_to_linear(AudioServer.get_bus_volume_db(1))
	sound_slider.value = db_to_linear(AudioServer.get_bus_volume_db(2))
	voice_slider.value = db_to_linear(AudioServer.get_bus_volume_db(3))
	settings_player.play("open")
	await settings_player.animation_finished
	settings_exit.disabled = false

func _on_settings_exit_pressed() -> void:
	settings_exit.disabled = true
	settings_player.play("close")
	await settings_player.animation_finished
	settings_menu.visible = false

func _on_controller_pressed() -> void:
	controller_settings.settings_open()

func _on_features_pressed() -> void:
	assist_settings.assist_open()

func _on_credits_pressed() -> void:
	credits.credits_open()
