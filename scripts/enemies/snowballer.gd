extends Area2D
@onready var plant: Area2D = $"."
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var shooting_timer: Timer = $ShootingCooldown
@onready var projectile = load("res://scenes/enemies/snowball_bullet.tscn")
@onready var hit_sound: AudioStreamPlayer = $HitSound

var speed = 50
var direction = -1
var min_shoot_intervals = [3, 2.5, 2, 1.5]
var max_shoot_intervals = [6, 4.5, 3.5, 3]
var min_delay
var max_delay
var health = 80
var hp_amounts = [65, 70, 75, 80]
var self_alive = true
signal player_died

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if "Flip" in self.name:
		direction *= -1
		animated_sprite_2d.flip_h = !animated_sprite_2d.flip_h
	min_delay = plant.get_meta("Min_Delay")
	max_delay = plant.get_meta("Max_Delay")
	shooting_timer.wait_time = randf_range(min_shoot_intervals[Global.difficulty] + min_delay, max_shoot_intervals[Global.difficulty] + max_delay)
	shooting_timer.start()
	health = hp_amounts[Global.difficulty]

func _on_shooting_timer_timeout() -> void:
	shooting_timer.stop()
	animated_sprite_2d.animation = "shoot"
	await animated_sprite_2d.animation_finished
	var bullet = projectile.instantiate()
	bullet.visible = false
	get_tree().get_root().add_child(bullet)
	bullet.global_position = global_position
	bullet.scale = plant.scale
	bullet.direction = direction
	if direction == -1:
		bullet.global_position.x -= 15
		bullet.sprite_2d.flip_h = true
	else:
		bullet.global_position.x += 15
	bullet.global_position.y -= 12
	if health <= 0:
		bullet.queue_free()
	bullet.player_shot.connect(bullet_shot_player)
	bullet.visible = true
	animated_sprite_2d.animation = "idle"
	animated_sprite_2d.play()
	shooting_timer.wait_time = randf_range(min_shoot_intervals[Global.difficulty] + min_delay, max_shoot_intervals[Global.difficulty] + max_delay)
	shooting_timer.start()
	# print("Projectile spawned")

func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player" and body.alive and self_alive:
		var voicelines = []
		Global.deaths["plants"] += 1
		if Global.deaths["plants"] == 2:
			voicelines.append(["They're tanky, but they can't hold out forever.", 2.5])
		elif Global.deaths["plants"] == 4:
			voicelines.append(["There's a video game in our universe called Plants vs Ghosts.", 3.5])
			voicelines.append(["I would recommend it to you, but...", 2])
			voicelines.append(["Well, you know...", 1.5])
			voicelines.append(["PTSD exists and stuff...", 1.5])
		elif Global.deaths["plants"] == 7:
			voicelines.append(["Outplanted by the plants...", 1.5])
		elif Global.deaths["plants"] == 10:
			voicelines.append(["Struggling with the plants still?", 1.5])
			voicelines.append(["Well, for one thing, it's best if you shoot from far away.", 3])
			voicelines.append(["You'll need the extra reaction time, trust me.", 2.5])
		elif Global.deaths["plants"] == 15:
			voicelines.append(["Just gonna mention something...", 1.5])
			voicelines.append(["Please don't go and rip out plants outside of the UPC.", 2])
			voicelines.append(["Or, at least, the non-harmful plants.", 2])
		player_died.emit(body, voicelines)

func take_damage(damage: int) -> void:
	hit_sound.play()
	health -= damage
	if health <= 0:
		shooting_timer.stop()
		self_alive = false
		animated_sprite_2d.animation = "hit"
		await animated_sprite_2d.animation_finished
		queue_free()

func bullet_shot_player(body) -> void:
	var voicelines = []
	Global.deaths["plants"] += 1
	if Global.deaths["plants"] == 2:
		voicelines.append(["They're tanky, but they can't hold out forever.", 2.5])
	elif Global.deaths["plants"] == 4:
		voicelines.append(["There's a video game in our universe called Plants vs Ghosts.", 3.5])
		voicelines.append(["I would recommend it to you, but...", 2])
		voicelines.append(["Well, you know...", 1.5])
		voicelines.append(["PTSD exists and stuff...", 1.5])
	elif Global.deaths["plants"] == 7:
		voicelines.append(["Outplanted by the plants...", 1.5])
	elif Global.deaths["plants"] == 10:
		voicelines.append(["Struggling with the plants still?", 1.5])
		voicelines.append(["Well, for one thing, it's best if you shoot from far away.", 3])
		voicelines.append(["You'll need the extra reaction time, trust me.", 2.5])
	elif Global.deaths["plants"] == 15:
		voicelines.append(["Just gonna mention something...", 1.5])
		voicelines.append(["Please don't go and rip out plants outside of the UPC.", 2])
		voicelines.append(["Or, at least, the non-harmful plants.", 2])
	elif Global.deaths["plants"] == 18:
		voicelines.append(["It looks like you're about to rage quit...", 2])
		voicelines.append(["Maybe have a short meditation break or something.", 2])
		voicelines.append(["You could play Tower Offense Simulator, watch the latest episode of Two Piece...", 3.5])
		voicelines.append(["Walk at a local park...", 1.5])
		voicelines.append(["No, that won't work, a park has plants in it.", 2.5])
	elif Global.deaths["plants"] == 20:
		voicelines.append(["AND THE PLANT VICTIM OF THE YEAR GOES TO...", 2.5])
		voicelines.append(["THE JUMPER!", 1])
		voicelines.append(["Or, well, whatever your name is.", 2])
	player_died.emit(body, voicelines)
