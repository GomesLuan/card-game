class_name Room
extends Node2D

signal exit_triggered(target_path: String, target_entry: StringName)

@onready var entries: Node2D = $Entries
@onready var exits: Node2D = $Exits

func _ready() -> void:
	print("Sala carregada: ", name)
	for room_exit in exits.get_children():
		room_exit.triggered.connect(exit_triggered.emit)

func get_entry_position(entry_name: StringName) -> Vector2:
	return entries.get_node(NodePath(entry_name)).global_position
