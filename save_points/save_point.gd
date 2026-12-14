@tool
class_name SavePoint
extends Area2D

signal player_entered(save_point: SavePoint)
signal player_exited(save_point: SavePoint)

func _ready() -> void:
	if Engine.is_editor_hint():
		return
	add_to_group("save_points")
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_entered.emit(self)

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_exited.emit(self)

# provisório, até você definir a aparência
func _draw() -> void:
	draw_circle(Vector2.ZERO, 8.0, Color.GOLD)
	draw_circle(Vector2.ZERO, 4.0, Color.DARK_ORANGE)
