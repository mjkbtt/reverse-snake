extends CanvasLayer

@onready var hud: CanvasLayer = $"../HUD"

func _ready() -> void:
	if get_tree().has_meta("skip_start_once"):
		get_tree().remove_meta("skip_start_once")
		hud.show()
		hide()
		get_tree().paused = false
		return

	hud.hide()
	get_tree().paused = true

func _on_start_button_pressed() -> void:
	hud.show()
	hide()
	get_tree().paused = false
