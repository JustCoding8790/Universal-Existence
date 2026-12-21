extends Area2D
@onready var trunkwalker: Area2D = $"."
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var shooting_timer: Timer = $ShootingCooldown
@onready var projectile = load("res://scenes/enemies/trunk_bullet.tscn")
@onready var hit_sound: AudioStreamPlayer = $HitSound

var speed = 50
var direction = -1
var speeds = [35, 50, 60, 75]
var min_shoot_intervals = [2.5, 2, 1.25, 0.75]
var max_shoot_intervals = [3, 2.5, 2.25, 1.75]
var health = 55
var hp_amounts = [25, 30, 35, 40]
var self_alive = true
signal player_died

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if "Flip" in self.name:
		direction *= -1
		animated_sprite_2d.flip_h = !animated_sprite_2d.flip_h
	speed = speeds[Global.difficulty]
	shooting_timer.wait_time = randf_range(min_shoot_intervals[Global.difficulty], max_shoot_intervals[Global.difficulty])
	shooting_timer.start()
	health = hp_amounts[Global.difficulty]

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	if animated_sprite_2d.animation == "walk":
		position.x += direction * speed * delta * self.scale.x

func _on_shooting_timer_timeout() -> void:
	shooting_timer.stop()
	animated_sprite_2d.animation = "shoot"
	await animated_sprite_2d.animation_finished
	var bullet = projectile.instantiate()
	bullet.visible = false
	get_tree().get_root().add_child(bullet)
	bullet.global_position = global_position
	bullet.scale = trunkwalker.scale
	bullet.direction = direction
	if direction == -1:
		bullet.global_position.x -= 15
		bullet.sprite_2d.flip_h = true
	else:
		bullet.global_position.x += 15
	bullet.global_position.y += 4
	if health <= 0:
		bullet.queue_free()
	bullet.player_shot.connect(bullet_shot_player)
	bullet.visible = true
	animated_sprite_2d.animation = "walk"
	animated_sprite_2d.play()
	shooting_timer.wait_time = randf_range(min_shoot_intervals[Global.difficulty], max_shoot_intervals[Global.difficulty])
	shooting_timer.start()
	# print("Projectile spawned")

func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player" and body.alive and self_alive:
		var voicelines = []
		Global.deaths["trunks"] += 1
		if Global.deaths["trunks"] == 2:
			voicelines.append(["Does their randomness mess you up?", 2])
			voicelines.append(["You see, they don't like visitors who get too close to them...", 3])
		elif Global.deaths["trunks"] == 5:
			voicelines.append(["Shooting from a distance would make killing the Trunkwalkers a breeze.", 3])
			voicelines.append(["But what happens when there's barely any way do such?", 2.5])
			voicelines.append(["You'll find a way to defeat them.", 1.5])
		elif Global.deaths["trunks"] == 7:
			voicelines.append(["I respect their boundaries.", 1.5])
			voicelines.append(["But, of course, they get in the way of things.", 2.5])
		player_died.emit(body, voicelines)
	elif body.name == "TileMapLayer" or body.name == "IceMapLayer":
		direction *= -1
		animated_sprite_2d.flip_h = !animated_sprite_2d.flip_h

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
	Global.deaths["trunks"] += 1
	if Global.deaths["trunks"] == 2:
		voicelines.append(["Does their randomness mess you up?", 2])
		voicelines.append(["You see, they don't like visitors who get too close to them...", 3])
	elif Global.deaths["trunks"] == 5:
		voicelines.append(["Shooting from a distance would make killing the Trunkwalkers a breeze.", 3])
		voicelines.append(["But what happens when there's barely any way do such?", 2.5])
		voicelines.append(["You'll find a way to defeat them.", 1.5])
	elif Global.deaths["trunks"] == 8:
		voicelines.append(["I respect their boundaries.", 1.5])
		voicelines.append(["But, of course, they get in the way of things...", 2.5])
	elif Global.deaths["trunks"] == 12:
		voicelines.append(["You may hate these Trunkwalkers however much you like...", 2.5])
		voicelines.append(["But they are vital to providing oxygen to breathe.", 2])
		voicelines.append(["Sorry, but they exist for a reason.", 2])
	elif Global.deaths["trunks"] == 17:
		voicelines.append(["Always be careful of where you jump.", 1.5])
		voicelines.append(["Especially when they randomly stop to shoot bullets.", 2])
		voicelines.append(["You can either jump into them or land on a bullet.", 2])
		
	player_died.emit(body, voicelines)
