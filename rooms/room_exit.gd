class_name RoomExit
extends Area2D

signal triggered(target_path: String, target_entry: StringName)

@export_file("*.tscn") var target_room_path: String
@export var target_entry: StringName = &"West"

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		triggered.emit(target_room_path, target_entry)
