extends Node2D

const CELL_SIZE := 16.0
const RIGHT_LIMIT := 584.0
const LEFT_LIMIT := 344.0
const TOP_LIMIT := 40.0
const BOTTOM_LIMIT := 280.0
const TURN_RIGHT_UP = preload("res://turn-right-up.png")
const TURN_RIGHT_DOWN = preload("res://turn-right-down.png")
const TURN_LEFT_UP = preload("res://turn-left-up.png")
const TURN_LEFT_DOWN = preload("res://turn-left-down.png")
const BODY = preload("res://body.png")

@onready var apple: Node2D = $"../Apple"
@onready var game_over_ui: CanvasLayer = $"../../GameOverUI"
@onready var final_score_label: Label = $"../../GameOverUI/Title/Menu/ScoreLabel"
@onready var best_score_label: Label = $"../../GameOverUI/Title/Menu/BestLabel"
@onready var new_best_label: Label = $"../../GameOverUI/Title/Menu/NewBestLabel"
@onready var decoy: Node2D = $"../Decoy"

@export var move_interval: float = 0.24
var elapsed: float = 0.0

func _process(delta: float) -> void:
	elapsed += delta
	if elapsed < move_interval:
		return
	elapsed = 0.0

	if $Head.position == apple.position:
		game_over()
		return
	var target_position: Vector2 = apple.position
	if decoy.visible:
		target_position = decoy.position
	var next_position: Vector2 = $Head.position
	var best_distance: float = INF

	for direction in [Vector2.RIGHT, Vector2.UP, Vector2.LEFT, Vector2.DOWN]:
		var candidate: Vector2 = $Head.position + direction * CELL_SIZE

		if candidate.x < LEFT_LIMIT or candidate.x > RIGHT_LIMIT:
			continue
		if candidate.y < TOP_LIMIT or candidate.y > BOTTOM_LIMIT:
			continue
		if candidate == $Body1.position or candidate == $Body2.position:
			continue

		var distance: float = (
			absf(candidate.x - target_position.x)
			+ absf(candidate.y - target_position.y)
		)
		if distance < best_distance:
			best_distance = distance
			next_position = candidate

	if next_position == $Head.position:
		return
	$Head/HeadSprite.rotation = (next_position - $Head.position).angle() + PI
	$Body3.position = $Body2.position
	$Body2.position = $Body1.position
	$Body1.position = $Head.position
	$Head.position = next_position
	var body1_to_head: Vector2 = $Head.position - $Body1.position
	var body1_to_body2: Vector2 = $Body2.position - $Body1.position
	# Хоёр хөршийн чиглэлийн нийлбэр буланг заана; шулуун бол (0, 0).
	var corner: Vector2 = body1_to_head + body1_to_body2
	var body1_sprite: Sprite2D = $Body1/BodySprite
	body1_sprite.rotation = 0.0

	# Буланд тохирох PNG, шулуун үед энгийн биеийн PNG-г сонгоно.
	if corner == Vector2(CELL_SIZE, -CELL_SIZE):
		body1_sprite.texture = TURN_RIGHT_UP
	elif corner == Vector2(CELL_SIZE, CELL_SIZE):
		body1_sprite.texture = TURN_RIGHT_DOWN
	elif corner == Vector2(-CELL_SIZE, -CELL_SIZE):
		body1_sprite.texture = TURN_LEFT_UP
	elif corner == Vector2(-CELL_SIZE, CELL_SIZE):
		body1_sprite.texture = TURN_LEFT_DOWN
	else:
		body1_sprite.texture = BODY
		if body1_to_head.x == 0.0:
			body1_sprite.rotation = PI / 2

	# Body2-ийн хоёр хөрш аль талд байгаагаар булангийн зургийг сонгоно.
	var body2_to_body1: Vector2 = $Body1.position - $Body2.position
	var body2_to_tail: Vector2 = $Body3.position - $Body2.position
	var body2_corner: Vector2 = body2_to_body1 + body2_to_tail
	var body2_sprite: Sprite2D = $Body2/BodySprite
	body2_sprite.rotation = 0.0
	if body2_corner == Vector2(CELL_SIZE, -CELL_SIZE):
		body2_sprite.texture = TURN_RIGHT_UP
	elif body2_corner == Vector2(CELL_SIZE, CELL_SIZE):
		body2_sprite.texture = TURN_RIGHT_DOWN
	elif body2_corner == Vector2(-CELL_SIZE, -CELL_SIZE):
		body2_sprite.texture = TURN_LEFT_UP
	elif body2_corner == Vector2(-CELL_SIZE, CELL_SIZE):
		body2_sprite.texture = TURN_LEFT_DOWN
	else:
		body2_sprite.texture = BODY
		if body2_to_body1.x == 0.0:
			body2_sprite.rotation = PI / 2

	# Сүүлний зураг бие рүүгээ залгагдах тал руугаа харна.
	$Body3/TailSprite.rotation = ($Body2.position - $Body3.position).angle() + PI

	if decoy.visible and $Head.position == decoy.position:
		decoy.hide()
		(decoy.get_node("LifeTimer") as Timer).stop()

	if $Head.position == apple.position:
		game_over()

func game_over() -> void:
	print("Game Over")
	final_score_label.text = "SCORE: %d" % int(apple.get("score"))
	var save_file := ConfigFile.new()
	var best_score: int = 0
	if FileAccess.file_exists("user://scores.cfg"):
		if save_file.load("user://scores.cfg") == OK:
			best_score = int(save_file.get_value("scores", "best", 0))
	var current_score: int = int(apple.get("score"))
	if current_score > best_score:
		new_best_label.show()
		best_score = current_score
		save_file.set_value("scores", "best", best_score)
		save_file.save("user://scores.cfg")
	best_score_label.text = "BEST: %d" % best_score
	apple.hide()
	game_over_ui.show()
	set_process(false)
	apple.set_process(false)


func _on_restart_button_pressed() -> void:
	get_tree().set_meta("skip_start_once", true)
	get_tree().reload_current_scene()

func speed_up() -> void:
#	100 оноо тутамд хөдөлгөөний зай 0.02 sec багасна
	move_interval = maxf(move_interval - 0.02, 0.16)
	print("Snake interval: ", move_interval)
