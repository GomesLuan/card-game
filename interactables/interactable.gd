@tool
class_name Interactable
extends Area2D

signal player_entered(interactable: Interactable)
signal player_exited(interactable: Interactable)

@export var prompt_text := "[E] Interagir"

func _ready() -> void:
	if Engine.is_editor_hint():
		return
	add_to_group("interactables")
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

# As subclasses sobrescrevem estes três:
func interact() -> void:
	pass

func can_interact() -> bool:
	return true

func _on_player_entered() -> void:
	pass

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_entered.emit(self)
		_on_player_entered()

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_exited.emit(self)
