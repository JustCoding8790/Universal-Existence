extends Area2D
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D
@onready var vulnerable_shape_2d: CollisionShape2D = $VulnerableShape2D
@onready var safe_shape_2d: CollisionShape2D = $SafeShape2D
@onready var danger_shape_2d: CollisionShape2D = $DangerShape2D
@onready var danger_shape_2d2: CollisionShape2D = $DangerShape2D2

var speed = 50
var direction = -1
var speeds = [20, 35, 50, 60]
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
			Global.deaths["mushrooms"] += 1
			if Global.deaths["mushrooms"] == 1:
				voicelines.append(["Bouncing on top of mushrooms can be used to skip an entire level!", 3])
				voicelines.append(["If you do it correctly, that is...", 1.5])
			elif Global.deaths["mushrooms"] == 2:
				voicelines.append(["Is this what you call being careful?", 2])
			elif Global.deaths["mushrooms"] == 3:
				voicelines.append(["You know you can just bounce on top of them to avoid being killed, right?", 4])
			elif Global.deaths["mushrooms"] == 5:
				voicelines.append(["You know, I remember hiding The Invasive One somewhere in the UPC.", 2.5])
				voicelines.append(["It kept spreading into the other levels.", 1.5])
				voicelines.append(["I forgot where I hid it.", 1.5])
				voicelines.append(["Definitely not in Natural Fields, though, that's for sure.", 2.5])
			player_died.emit(body, voicelines)
		elif body.name == "TileMapLayer" or body.name == "IceMapLayer":
			direction *= -1
			animated_sprite_2d.flip_h = !animated_sprite_2d.flip_h
	elif hit_shape_node == vulnerable_shape_2d:
		if body.name == "Player" and body.alive:
			alive = false
			body.jump_boost()
			animated_sprite_2d.animation = "hit"
			await animated_sprite_2d.animation_finished
			queue_free()
