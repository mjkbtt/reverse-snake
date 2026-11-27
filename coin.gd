extends Node2D

@onready var apple: Node2D = $"../Apple"
@onready var snake: Node2D = $"../Snake"
@onready var decoy: Node2D = $"../Decoy"

var cells: Array[Vector2] = []

func _ready() -> void:
	for y in range(40, 281, 16):
		for x in range(344, 585, 16):
			cells.append(Vector2(x, y))
	print("Coin cells: ", cells.size())
	place_on_free_cell()
	print("Coin position: ", position)

#	false бол тэр нүд эзлэгдсэн, true бол сул
func is_cell_free(cell: Vector2) -> bool:
	if cell == apple.position:
		return false
	if decoy.visible and cell == decoy.position:
		return false
	for part_name in ["Head", "Body1", "Body2", "Body3"]:
		var part: Node2D = snake.get_node(part_name) as Node2D
		if cell == part.position:
			return false
	return true

func place_on_free_cell() -> void:
	var free_cells: Array[Vector2] = []
	for cell in cells:
		if is_cell_free(cell):
			free_cells.append(cell)

	if free_cells.is_empty():
		hide()
		return

	position = free_cells.pick_random()
	show()
#	зоосон дээр могой байгаа эсэхийг шалгана
func _process(_delta: float) -> void:
	$Visual.visible = visible and is_cell_free(position)
