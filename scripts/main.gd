extends Node2D
@onready var score_label: Label = $HUD/ScorePanel/ScoreLabel
@onready var fade: ColorRect = $HUD/Fade
@onready var voice_captions: Label = $HUD/VoiceCaptions
@onready var bgm_player: AudioStreamPlayer = $AudioStreamPlayer
@onready var main_menu: Control = $"HUD/Main Menu"

var score: int = 0
var prev_score: int = 0
var voiceline_active = false
var voiceline_queue = []
var player_safe = false

var current_level_root: Node = null

var failsafe_level = -1	# prevent multiple collisions of the exit from skipping more than 1 level

signal reset_gravity

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	AudioServer.set_bus_volume_db(0, linear_to_db(0.75))
	AudioServer.set_bus_volume_db(1, linear_to_db(0.75))
	AudioServer.set_bus_volume_db(2, linear_to_db(0.75))
	AudioServer.set_bus_volume_db(3, linear_to_db(0.75))
	fade.modulate.a = 1.0
	current_level_root = get_node("LevelRoot")
	main_menu.game_start.connect(start_game)
	await _load_level(Global.world, Global.level, true, false)

func _process(_delta: float) -> void:
	if Global.voicelines_activated:
		if len(voiceline_queue) > 0 and not voiceline_active:
			voiceline_active = true
			voice_captions.visible = true
			print(voiceline_queue[0][0])
			voice_captions.text = voiceline_queue[0][0]
			await get_tree().create_timer(voiceline_queue[0][1]).timeout
			voiceline_queue.remove_at(0)
			voice_captions.visible = false
			await get_tree().create_timer(0.25).timeout
			voiceline_active = false
		elif not voiceline_active:
			voice_captions.visible = false
	else:
		voice_captions.visible = false
		voiceline_queue.clear()

# --------------------
# LEVEL MANAGEMENT
# --------------------

func _load_level(world_number: int, level_number: int, first_load: bool, reset_score: bool) -> void:
	# Remove immunity
	player_safe = false
	# Prevent pausing during loading
	Global.can_pause = false
	
	# Fade out
	if not first_load:
		await _fade(1.0)
	
	if reset_score:
		score = prev_score
		score_label.text = "SCORE\n%s" % prev_score
	else: 
		prev_score = score
	
	# Delete current level
	if current_level_root:
		current_level_root.queue_free()
	
	# Change level
	var level_path = "res://scenes/levels/level_%s-%s%s_%s.tscn" % [world_number, level_number, Global.secret_letter, Global.difficulty]
	var packed_scene = load(level_path) as PackedScene
	if packed_scene == null:
		push_error("WHY DOES IT NOT WORK RAHHHH (load failed)" + level_path)
		return

	current_level_root = packed_scene.instantiate()
	add_child(current_level_root)
	current_level_root.name = "LevelRoot"
	_setup_level(current_level_root)
	reset_gravity.emit()
	
	for i in range(len(Global.temp_fruits)):
		Global.temp_fruits[i] = 0
	if Global.level_deaths == 0 and not reset_score:
		if world_number == 1 and level_number == 1 and Global.secret_letter == "":
			voiceline_queue.append(["...", 2])
			voiceline_queue.append(["Oh! A jumper arrived!", 1.5])
			voiceline_queue.append(["Hey there! Welcome to the UPC!", 1.5])
			voiceline_queue.append(["You know, the Universal Platforming Course.", 2])
			voiceline_queue.append(["Wanted to prepare for the inevitable big threat that will strike the universe one day?", 4])
			voiceline_queue.append(["Then you came to the right place!", 2])
			print(len(voiceline_queue))
		elif world_number == 1 and level_number == 1 and Global.secret_letter == "A":
			voiceline_queue.append(["Wow! I haven't seen snow in years!", 2.5])
			voiceline_queue.append(["Anyways, the snow isn't going to be sticking around Natural Fields for long.", 3.5])
			voiceline_queue.append(["So better enjoy your time here!", 2])
		elif world_number == 1 and level_number == 1 and Global.secret_letter == "B":
			voiceline_queue.append(["Who's ready for a snowball fight?!", 2])
			voiceline_queue.append(["Or, well, a 1v6 snowball fight...", 2.5])
		elif world_number == 1 and level_number == 1 and Global.secret_letter == "C":
			voiceline_queue.append(["Ah yes, the near-immortal Frostshrooms!", 2.5])
			voiceline_queue.append(["And Bee Good seems to have become Bee Jolly!", 3])
		elif world_number == 1 and level_number == 2:
			voiceline_queue.append(["Ever heard of jumping while you fall?", 2])
			voiceline_queue.append(["Try it out!", 1])
		elif world_number == 1 and level_number == 3:
			voiceline_queue.append(["Just collect the apples for points. Simple.", 2])
			voiceline_queue.append(["Not like there's any other fruits around...", 2])
		elif world_number == 1 and level_number == 4:
			voiceline_queue.append(["You know 'em. You love 'em. They're spikes.", 2])
			voiceline_queue.append(["Or, well... the bane of a platformer's existence.", 2])
		elif world_number == 1 and level_number == 5:
			voiceline_queue.append(["Watch where you go or you'll be SNAILed! Ha!", 2])
			voiceline_queue.append(["Sorry. Just avoid them.", 1.5])
		elif world_number == 1 and level_number == 6:
			voiceline_queue.append(["Time for a snail party! Complete with a...", 2.5])
			voiceline_queue.append(["...what are you supposed to be anyways?", 2])
		elif world_number == 1 and level_number == 7:
			voiceline_queue.append(["Keep an eye open for those Wooden Patrollers. They're faster than you think.", 3])
			voiceline_queue.append(["Actually, wait, don't keep an eye open. Those spikes are gonna poke 'em out.", 4])
		elif world_number == 1 and level_number == 8:
			voiceline_queue.append(["Behold, it's the Pit of Doom!", 1.5])
			voiceline_queue.append(["Wait, since when could they walk on spikes?", 2])
		elif world_number == 1 and level_number == 9:
			voiceline_queue.append(["It's time for you to face your first true test.", 1.5])
			voiceline_queue.append(["...What do you mean everything got smaller?", 2])
		elif world_number == 1 and level_number == 10:
			voiceline_queue.append(["These Trunkwalkers sure will be a blast!", 2])
			voiceline_queue.append(["No, wait, I executed that joke wrong. Oops...", 3])
		elif world_number == 1 and level_number == 11:
			voiceline_queue.append(["A friend of mine said plants won't hurt you.", 2])
			voiceline_queue.append(["That's mostly true, it's just that these ones will.", 2.5])
		elif world_number == 1 and level_number == 12:
			voiceline_queue.append(["In the real Natural Fields, everyone likes to get lost in the flowery maze.", 3])
			voiceline_queue.append(["Unfortunately, this level is a very bad impression of that...", 2.5])
		elif world_number == 1 and level_number == 13 and Global.secret_letter == "":
			voiceline_queue.append(["You better defeat all those plants and bees.", 2])
			voiceline_queue.append(["Or just use a mushroom. Bee careful out there!", 2.5])
		elif world_number == 1 and level_number == 13 and Global.secret_letter == "A":
			voiceline_queue.append(["Wait a minute...", 1])
			voiceline_queue.append(["You aren't supposed to be here!", 1.5])
			voiceline_queue.append(["Now the bees of the Artifical Hive are going to chase you!", 2.5])
		elif world_number == 1 and level_number == 14:
			bgm_player.stream = load("res://assets/audio/music/boss_bee_good.ogg")
			bgm_player.volume_db = -27
			bgm_player.play()
			voiceline_queue.append(["Bee Good will serve to you a good challenge.", 2])
			voiceline_queue.append(["But she isn't morally good herself, though...", 2])
		elif world_number == 1 and level_number == 15:
			pass
	elif Global.difficulty_changed:
		if Global.domainus_diff_changed:
			Global.disagreed_diff_changes += 1
			if Global.disagreed_diff_changes == 1:
				voiceline_queue.append(["Disagreeing with my change?", 1])
				voiceline_queue.append(["How about you turn off Adaptive Difficulty in settings?", 2])
				voiceline_queue.append(["It would waste less time.", 1])
			elif Global.disagreed_diff_changes == 2:
				voiceline_queue.append(["Adaptive Difficulty is in the Speedrun/Assist Features of the settings menu.", 2.5])
				voiceline_queue.append(["Just turn it off...", 1])
			elif Global.disagreed_diff_changes == 3:
				voiceline_queue.append(["TURN.", 0.5])
				voiceline_queue.append(["OFF.", 0.5])
				voiceline_queue.append(["ADAPTIVE.", 0.5])
				voiceline_queue.append(["DIFFICULTY!!", 1])
		elif Global.deaths_since_change < 3:
			Global.quick_diff_changes += 1
			if Global.quick_diff_changes == 1:
				voiceline_queue.append(["Already changing the difficulty?", 1.5])
				voiceline_queue.append(["You should at least have several good attempts before switching so quickly. Jeez.", 3])
			elif Global.quick_diff_changes == 2:
				voiceline_queue.append(["Just go with it.", 1])
				voiceline_queue.append(["Please. For my sanity.", 2])
				voiceline_queue.append(["Or, well, our sanity...", 2])
			elif Global.quick_diff_changes == 3:
				voiceline_queue.append(["I'm starting to regret giving you access to the difficulty settings...", 3.5])
			elif Global.quick_diff_changes == 4:
				voiceline_queue.append(["Oh boy.", 1])
				voiceline_queue.append(["Here we go again...", 1.5])
		elif Global.difficulty == 0:
			Global.switched_to_hard += 1
			if Global.switched_to_hard == 1:
				voiceline_queue.append(["Really? Hard? The easiest difficulty?", 2])
				voiceline_queue.append(["I'm pretty sure you can handle Extra Hard at least.", 2])
				voiceline_queue.append(["...Well, maybe.", 2])
			elif Global.switched_to_hard == 2:
				voiceline_queue.append(["Really sticking to the bottom, aren't you?", 2])
				voiceline_queue.append(["Are you a speedrunner?", 1])
				voiceline_queue.append(["Cause if you didn't know, there's speedrun options in the settings menu.", 2.5])
			elif Global.switched_to_hard == 3:
				voiceline_queue.append(["Huh.", 0.5])
		elif Global.difficulty == 3:
			Global.switched_to_extreme += 1
			if Global.switched_to_extreme == 1:
				voiceline_queue.append(["Extreme, huh?", 1])
				voiceline_queue.append(["If you're sure that you can handle it, then go ahead...", 2.5])
			elif Global.switched_to_extreme == 2:
				voiceline_queue.append(["A spicy choice.", 1])
				voiceline_queue.append(["Well, good luck then.", 1.5])
			elif Global.switched_to_extreme == 3:
				voiceline_queue.append(["Interesting...", 1])
		else:
			Global.normal_diff_changes += 1
			if Global.normal_diff_changes == 1:
				voiceline_queue.append(["Oh? You changed the difficulty yourself.", 1.5])
				voiceline_queue.append(["Well, if you think it fits you then go ahead.", 2])
			elif Global.normal_diff_changes == 2:
				voiceline_queue.append(["Looks like someone knows their limits...", 2])
		Global.difficulty_changed = false
		Global.deaths_since_change = 0
	# Fade in
	await _fade(0.0)
	Global.can_pause = true

func _setup_level(level_root: Node) -> void:
	# Connect pause menu
	var pause_menu = level_root.get_node_or_null("Player").get_node_or_null("Pause")
	if pause_menu:
		pause_menu.difficulty_changed.connect(_load_level)

	# Connect exit
	var exit = level_root.get_node_or_null("Exit")
	if exit:
		exit.body_entered.connect(_on_exit_body_entered)
	
	var secret_exit = level_root.get_node_or_null("SecretExit")
	if secret_exit:
		secret_exit.body_entered.connect(_on_secret_exit_body_entered)
	
	# Connect traps
	var traps = level_root.get_node_or_null("Traps")
	if traps:
		for trap in traps.get_children():
			trap.player_died.connect(_on_player_died)
	
	# Connect enemies
	var enemies = level_root.get_node_or_null("Enemies")
	if enemies:
		for enemy in enemies.get_children():
			enemy.player_died.connect(_on_player_died)
		if enemies.has_meta("Enemies_Left"):
			enemies.boss_defeated.connect(_on_boss_defeated)
			enemies.player_defeated.connect(_on_player_died)
	
	# Connect collectibles
	var apples = level_root.get_node_or_null("Apples")
	if apples:
		for apple in apples.get_children():
			apple.collected.connect(increase_score.bind(1))
	var melons = level_root.get_node_or_null("Melons")
	if melons:
		for melon in melons.get_children():
			melon.collected.connect(increase_score.bind(2))
	
	# Connect falling snow
	var snow_timer = level_root.get_node_or_null("SnowTimer")
	if snow_timer:
		level_root.player_died.connect(_on_player_died)
		level_root.score_increased.connect(increase_score.bind(1))

# --------------------
# SIGNAL HANDLERS
# --------------------

func start_game() -> void:
	Global.level += 1
	await _load_level(Global.world, Global.level, false, false)

func _on_exit_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		if Global.training:
			body.can_move = false
			await _load_level(Global.world, Global.level, false, true)
		elif failsafe_level == -1:
			Global.secret_letter = ""
			failsafe_level = Global.level
			# print(body.name)
			Global.level += 1
			for i in range(len(Global.temp_fruits)):
				Global.fruits[i] += Global.temp_fruits[i]
			body.can_move = false
			if Global.level_deaths >= 12:
				if Global.levels_with_many_deaths == 1:
					voiceline_queue.append(["Finally...", 0.5])
					voiceline_queue.append(["That took you a while.", 1])
				elif Global.levels_with_many_deaths == 2:
					voiceline_queue.append(["Phew...", 1])
					voiceline_queue.append(["And I thought you'd make me late to a meeting with the council.", 2.5])
					voiceline_queue.append(["Don't worry about what the council is for now.", 2])
			elif Global.level_deaths <= 1 and Global.level >= 10 and Global.adaptive_dfficulty:
				Global.flawless_levels += 1
				if Global.flawless_levels == 1:
					if Global.level_deaths == 0:
						voiceline_queue.append(["First try?!", 0.5])
					else:
						voiceline_queue.append(["Second try?!", 0.5])
					voiceline_queue.append(["Well, looks like I'm increasing the difficulty then.", 2.5])
					if Global.difficulty == 3:
						voiceline_queue.append(["Wait, you're at the hardest difficulty already?!", 2])
						voiceline_queue.append(["Nevermind then...", 1])
					else:
						Global.difficulty += 1
						voiceline_queue.append(["I don't want you breezing through this, alright?", 2.5])
						voiceline_queue.append(["That's not the point of a platforming course.", 2])
				elif Global.flawless_levels == 2:
					if Global.level_deaths == 0:
						voiceline_queue.append(["First try again?!", 1])
					else:
						voiceline_queue.append(["Second try again?!", 1])
					if Global.difficulty == 3:
						voiceline_queue.append(["And you're still on Extreme?!", 1.5])
						voiceline_queue.append(["Wow...", 0.5])
					else:
						Global.difficulty += 1
						voiceline_queue.append(["Well, looks like I'm increasing the difficulty another time.", 3])
				else:
					if Global.difficulty == 3:
						voiceline_queue.append(["Seems like I need to make a new difficulty soon...", 2])
					else:
						Global.difficulty += 1
						voiceline_queue.append(["Here we go again.", 1])
						voiceline_queue.append(["Let's just increase that difficulty level once more...", 2])
				Global.domainus_diff_changed = true
			Global.level_deaths = 0
			await _load_level(Global.world, Global.level, false, false)
			failsafe_level = -1

func _on_secret_exit_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		if Global.training:
			body.can_move = false
			await _load_level(Global.world, Global.level, false, true)
		else:
			if Global.secret_letter == "":
				Global.secret_letter = "A"
			elif Global.last_secret_letters[Global.level] == Global.secret_letter:
				Global.secret_letter = ""
			else:
				Global.secret_letter = Global.secret_letters[Global.secret_letters.find(Global.secret_letter) + 1]
			
			await _load_level(Global.world, Global.level, false, false)

func _on_player_died(body, voicelines) -> void:
	if player_safe:
		return
	body.die()
	if Global.deaths_since_change < 3:
		Global.domainus_diff_changed = false
	Global.level_deaths += 1
	Global.deaths_since_change += 1
	if Global.level_deaths % 12 == 0 and Global.difficulty >= 1 and Global.adaptive_dfficulty:
		Global.levels_with_many_deaths += 1
		Global.difficulty -= 1
		if Global.levels_with_many_deaths == 1:
			voiceline_queue.append(["I reduced the difficulty for you.", 1.5])
			voiceline_queue.append(["You seem to be having trouble, and I don't want you struggling so much out here.", 3.5])
		elif Global.levels_with_many_deaths == 2:
			voiceline_queue.append(["I think I'll have to reduce the difficulty another time.", 2.5])
			voiceline_queue.append(["I'd rather have you pass a level of your skill level than keep failing on a higher difficulty.", 3.5])
		elif Global.levels_with_many_deaths == 3:
			voiceline_queue.append(["And I reduced the difficulty, again...", 2])
			voiceline_queue.append(["Maybe you should go take a relaxation break.", 2])
			voiceline_queue.append(["The real Natural Fields sure is peacefully quiet.", 2])
			voiceline_queue.append(["No stationary triangles or hostile enemies around there.", 2])
		else:
			voiceline_queue.append(["And I reduced the difficulty, again...", 2])
		Global.domainus_diff_changed = true
	elif len(voicelines) > 0:
		for line in voicelines:
			voiceline_queue.append([line[0], line[1]])

func _on_boss_defeated() -> void:
	player_safe = true
	bgm_player.stream = load("res://assets/audio/music/boss_victory.ogg")
	bgm_player.play()
	for i in range(5):
		increase_score(1)
		await get_tree().create_timer(0.75).timeout
	if Global.secret_letter == "":
		Global.level += 1
	else:
		Global.secret_letter = Global.secret_letters[Global.secret_letters.find(Global.secret_letter) + 1]
	await _load_level(Global.world, Global.level, false, false)
	await bgm_player.finished
	bgm_player.volume_db = -18
	bgm_player.stream = load("res://assets/audio/music/hub_ambience.ogg")
	bgm_player.play()

# --------------------
# SCORE
# --------------------

func increase_score(amount: int) -> void:
	# Amount depends on collectible
	score += amount
	print(score)
	score_label.text = "SCORE\n%s" % score

# --------------------
# FADE
# --------------------

func _fade(to_alpha: float) -> void:
	var tween := create_tween()
	tween.tween_property(fade, "modulate:a", to_alpha, 0.5)
	await tween.finished
