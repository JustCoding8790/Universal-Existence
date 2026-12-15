extends Panel
@onready var settings_menu: Panel = $"."
@onready var settings_player: AnimationPlayer = $SettingsPlayer

@onready var master_slider: HSlider = $LeftMarginContainer2/VBoxContainer/AudioVBox/MasterVBox/MasterSlider
@onready var music_slider: HSlider = $LeftMarginContainer2/VBoxContainer/AudioVBox/MusicVBox/MusicSlider
@onready var sound_slider: HSlider = $LeftMarginContainer2/VBoxContainer/AudioVBox/SoundVBox/SoundSlider
@onready var voice_slider: HSlider = $LeftMarginContainer2/VBoxContainer/AudioVBox/VoiceVBox/VoiceSlider
@onready var settings_exit: Button = $Exit2

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_settings_pressed() -> void:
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
