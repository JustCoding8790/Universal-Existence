extends Node2D
@onready var projectile = load("res://scenes/enemies/snowball_bullet.tscn")
@onready var snow_timer: Timer = $SnowTimer
@onready var score_timer: Timer = $ScoreTimer
@onready var tile_map_layer: TileMapLayer = $TileMapLayer

signal player_died
signal score_increased

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	snow_timer.start()
	score_timer.start()

'''# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass'''

func _on_snow_timer_timeout() -> void:
	var snow = projectile.instantiate()
	snow.visible = false
	get_tree().get_root().add_child(snow)
	snow.global_position.x = randi_range(60, 1500)
	snow.global_position.y = -20
	snow.scale = tile_map_layer.scale
	snow.z_index = 1
	snow.player_shot.connect(snow_caught_player)
	snow.visible = true
	snow_timer.wait_time = randf_range(0.1, 0.2)
	snow_timer.start()

func snow_caught_player(body) -> void:
	player_died.emit(body, [])

func _on_score_timer_timeout() -> void:
	score_increased.emit()
	score_timer.start()
