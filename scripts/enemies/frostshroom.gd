extends Area2D
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D
@onready var vulnerable_shape_2d: CollisionShape2D = $VulnerableShape2D
@onready var safe_shape_2d: CollisionShape2D = $SafeShape2D
@onready var danger_shape_2d: CollisionShape2D = $DangerShape2D
@onready var danger_shape_2d2: CollisionShape2D = $DangerShape2D2

var speed = 50
var direction = -1
var speeds = [15, 25, 40, 50]
var alive = true
signal player_died

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if "Flip" in self.name:
		direction *= -1
		animated_sprite_2d.flip_h = !animated_sprite_2d.flip_h
	speed = speeds[Global.difficulty]

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	position.x += direction * speed * delta * self.scale.x

#func _on_timer_timeout() -> void:
#	direction *= 1
#	animated_sprite_2d.flip_h = !animated_sprite_2d.flip_h

func _on_body_shape_entered(_body_rid: RID, body: Node2D, _body_shape_index: int, local_shape_index: int) -> void:
	var shape_owner_id = shape_find_owner(local_shape_index)
	var hit_shape_node = shape_owner_get_owner(shape_owner_id)
	if hit_shape_node == collision_shape_2d and alive:
		if body.name == "Player" and body.alive:
			var voicelines = []
			Global.deaths["frostshrooms"] += 1
			if Global.deaths["frostshrooms"] == 1:
				voicelines.append(["You can jump, but they can't die.", 2])
			elif Global.deaths["frostshrooms"] == 2:
				voicelines.append(["Frostshrooms were built to last against jumpers.", 2])
				voicelines.append(["You can thank evolution later!", 1.5])
			elif Global.deaths["frostshrooms"] == 3:
				voicelines.append(["They may always exist, but so does your ability to bounce off of them.", 4])
			elif Global.deaths["frostshrooms"] == 5:
				voicelines.append(["Not the best icebreaker I've seen...", 2])
			elif Global.deaths["frostshrooms"] == 5:
				voicelines.append(["And to this day, the jumper kept dying to Frostshrooms.", 3])
				voicelines.append(["Over and over...", 2])
			player_died.emit(body, voicelines)
		elif "MapLayer" in body.name:
			direction *= -1
			animated_sprite_2d.flip_h = !animated_sprite_2d.flip_h
	elif hit_shape_node == vulnerable_shape_2d:
		if body.name == "Player" and body.alive:
			body.jump_boost(true)
