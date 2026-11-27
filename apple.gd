extends Node2D

#нэг нүдний pixel 16
const CELL_SIZE := 16.0
const RIGHT_LIMIT := 584.0
const LEFT_LIMIT := 344.0
const TOP_LIMIT := 40.0
const BOTTOM_LIMIT := 280.0
#0.18 sec тутамд нэг нүд хөдөлнө
@export var move_interval: float = 0.18
var move_wait: float = 0.0
@onready var snake: Node2D = $"../Snake"
@onready var coin: Node2D = $"../Coin"
@onready var decoy: Node2D = $"../Decoy"
@onready var score_label: Label = $"../../HUD/ScoreLabel"
@onready var life_timer: Timer = $"../Decoy/LifeTimer"
@onready var cooldown_timer: Timer = $CooldownTimer
@onready var decoy_label: Label = $"../../HUD/DecoyLabel"

var score: int = 0


func _process(delta: float) -> void:
	if Input.is_action_just_pressed("use_decoy") and cooldown_timer.is_stopped():
		decoy.position = position
		decoy.hide()
		life_timer.start()
		cooldown_timer.start()
	if cooldown_timer.is_stopped():
		decoy_label.text = "SPACE: READY"
	else:
		decoy_label.text = "SPACE: %ds" % ceili(cooldown_timer.time_left)

	move_wait = maxf(move_wait - delta, 0.0)
	if move_wait > 0.0:
		return

# delta move_wait ашиглан товч дараастай байсаар байх юм бол хөдлөөд л байна
	if Input.is_action_pressed("move_right"):
		position.x = minf(position.x + CELL_SIZE, RIGHT_LIMIT)
	elif Input.is_action_pressed("move_left"):
		position.x = maxf(position.x - CELL_SIZE, LEFT_LIMIT)
	elif Input.is_action_pressed("move_down"):
		position.y = minf(position.y + CELL_SIZE, BOTTOM_LIMIT)
	elif Input.is_action_pressed("move_up"):
		position.y = maxf(position.y - CELL_SIZE, TOP_LIMIT)
	else:
		return

	move_wait = move_interval
	
	for part_name in ["Head", "Body1", "Body2", "Body3"]:
		var part: Node2D = snake.get_node(part_name) as Node2D
		if position == part.position:
			snake.call("game_over")
			return

	# Алим өөр нүдэнд очсоны дараа л хуурмаг алимыг харуулна.
	if not life_timer.is_stopped() and position != decoy.position:
		decoy.show()

	if coin.visible and position == coin.position:
		coin.call("place_on_free_cell")
		score += 50
		score_label.text = "SCORE: %d" % score
		if score % 150 == 0:
			snake.call("speed_up")


func _on_life_timer_timeout() -> void:
	decoy.hide()
