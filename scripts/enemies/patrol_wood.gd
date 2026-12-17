extends Area2D
@onready var bee: Area2D = $"."
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var accel_timer: Timer = $AccelTimer
@onready var idle_timer: Timer = $IdleTimer

var speed = 100
var direction = 1	# 1 = Right, 2 = Up, 3 = Left. 4 = Down
var hor_cycle_dir = 1
var ver_cycle_dir = 1
var speeds = [110, 140, 175, 200]
var idle_times = [1, 0.7, 0.5, 0.3]
var speed_multiplier = 1
signal player_died

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if get_meta("Rev_HCycling"):
		hor_cycle_dir = -1
	if get_meta("Rev_VCycling"):
		ver_cycle_dir = -1
	direction = get_meta("Start_Direction")
	speed = speeds[Global.difficulty]
	idle_timer.wait_time = idle_times[Global.difficulty]
	idle_timer.start()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	if idle_timer.time_left == 0:
		if accel_timer.time_left > 0:
			speed_multiplier = (0.5 - accel_timer.time_left) * 2
		else:
			speed_multiplier = 0.8
		if direction == 1:
			position.x += speed * delta * self.scale.x * speed_multiplier * hor_cycle_dir
		elif direction == 2:
			position.y -= speed * delta * self.scale.x * speed_multiplier * ver_cycle_dir
		elif direction == 3:
			position.x -= speed * delta * self.scale.x * speed_multiplier * hor_cycle_dir
		elif direction == 4:
			position.y += speed * delta * self.scale.x * speed_multiplier * ver_cycle_dir

func _on_idle_timer_timeout() -> void:
	accel_timer.wait_time = 0.4
	# print("Accelerating speed...")
	accel_timer.start()

func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		var voicelines = []
		Global.deaths["patrol_wood"] += 1
		if Global.deaths["patrol_wood"] == 1:
			voicelines.append(["Looks like someone's feeling a bit sharp today...", 2.5])
		elif Global.deaths["patrol_wood"] == 2:
			voicelines.append(["The Wooden Patrollers are honestly really bad at their job.", 2.5])
			voicelines.append(["Mainly because of how predictable their movement is.", 2.5])
			voicelines.append(["I gotta dock their paychecks soon.", 1.5])
		elif Global.deaths["patrol_wood"] == 4:
			voicelines.append(["\"Hey! I need more jumpers to eat!\"", 2])
			voicelines.append(["\"Yeah, come on, it's been an eternity!\"", 2.5])
			voicelines.append(["I hate their voices...", 1])
		elif Global.deaths["patrol_wood"] == 7:
			voicelines.append(["Better plan your steps ahead if you want to get past them.", 2.5])
			voicelines.append(["Or don't. Depends if you like getting squashed and eaten.", 3])
			voicelines.append(["They never brush their teeth, by the way, so...", 2.5])
		elif Global.deaths["patrol_wood"] == 10:
			voicelines.append(["Sorry, but can you please stop dying to them?", 2.5])
			voicelines.append(["The other Wooden Patrollers are gonna get jealous that you're feeding them free food.", 4])
			voicelines.append(["Next thing you know, they'll be like a pack of uncoordinated dogs.", 3.5])
		player_died.emit(body, voicelines)
	elif body.name == "TileMapLayer":
		idle_timer.start()
		if direction == 1:
			position.x -= hor_cycle_dir * 8
			if hor_cycle_dir == 1:
				animated_sprite_2d.animation = "right_hit"
			else:
				animated_sprite_2d.animation = "left_hit"
		elif direction == 2:
			position.y += ver_cycle_dir * 8
			if ver_cycle_dir == 1:
				animated_sprite_2d.animation = "top_hit"
			else:
				animated_sprite_2d.animation = "bottom_hit"
		elif direction == 3:
			position.x += hor_cycle_dir * 8
			if hor_cycle_dir == 1:
				animated_sprite_2d.animation = "left_hit"
			else:
				animated_sprite_2d.animation = "right_hit"
		elif direction == 4:
			position.y -= ver_cycle_dir * 8
			if ver_cycle_dir == 1:
				animated_sprite_2d.animation = "bottom_hit"
			else:
				animated_sprite_2d.animation = "top_hit"
		await animated_sprite_2d.animation_finished
		animated_sprite_2d.stop()
		animated_sprite_2d.animation = "idle"
		animated_sprite_2d.play()
		if direction == 4:
			direction = 1
		else:
			direction += 1
			# print(direction)
