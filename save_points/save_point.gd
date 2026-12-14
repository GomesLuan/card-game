@tool
class_name SavePoint
extends Interactable

signal stepped_on(save_point: SavePoint)
signal rest_requested

func _init() -> void:
	prompt_text = "[E] Descansar"

func _on_player_entered() -> void:
	stepped_on.emit(self)

func interact() -> void:
	rest_requested.emit()

# provisório, até você definir a aparência
func _draw() -> void:
	draw_circle(Vector2.ZERO, 8.0, Color.GOLD)
	draw_circle(Vector2.ZERO, 4.0, Color.DARK_ORANGE)
