extends Panel
@onready var level_root: Node2D = $"../.."
@onready var timer_label: Label = $TimerLabel
@onready var survival_timer: Timer = $SurvivalTimer
@onready var open_door_timer: Timer = $OpenDoorTimer

var timed_door
var triggered = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var timed_door = level_root.get_node_or_null("DoorMapLayer")

func _process(delta: float) -> void:
	if not timed_door:	# Constant recheck in case
		timed_door = level_root.get_node_or_null("DoorMapLayer")
	if survival_timer.time_left > 0:
		timer_label.text = "DOOR UNLOCKED IN:\n" + str(floor(survival_timer.time_left))
	if open_door_timer.time_left > 0 and timed_door:
		timed_door.global_position.y += get_meta("Opening_Speed") * delta

func _start_timer(body: Node2D) -> void:
	if body.name == "Player" and not triggered:
		triggered = true
		survival_timer.wait_time = get_meta("Survival_Time")
		survival_timer.start()

func _on_survival_timer_timeout() -> void:
	if timed_door:
		open_door_timer.start()
		print("Opening door...")
