extends Area2D
@onready var sprite_2d: Sprite2D = $Sprite2D
@onready var lifetime: Timer = $Lifetime

var SPEED = 150
var speeds = [100, 120, 135, 150]
var FALL_SPEED = 200
var fall_speeds = [120, 150, 180, 200]
var direction = -1
signal player_shot

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	SPEED = randi_range(speeds[Global.difficulty] - 20, speeds[Global.difficulty] + 20)
	FALL_SPEED = randi_range(fall_speeds[Global.difficulty] - 20, fall_speeds[Global.difficulty] + 20)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	if Global.secret_letter == "D":	
		global_position.x += -1 * speeds[Global.difficulty] * delta
		global_position.y += FALL_SPEED * delta
	else:
		global_position.x += direction * SPEED * delta
		global_position.y += FALL_SPEED * delta * min(15 - lifetime.time_left, 2)

func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player" and body.alive:
		player_shot.emit(body)
		queue_free()
	elif "MapLayer" in body.name and not (Global.level == 1 and Global.secret_letter == "D"):
		queue_free()

func _on_lifetime_timeout() -> void:
	queue_free()
