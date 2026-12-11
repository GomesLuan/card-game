extends Node2D

@export var first_room: PackedScene
@export var first_entry: StringName = &"West"

@onready var player: CharacterBody2D = $Player
@onready var room_holder: Node2D = $RoomHolder

var current_room: Room

func _ready() -> void:
	change_room(first_room, first_entry)

func change_room(scene: PackedScene, entry: StringName) -> void:
	if current_room:
		room_holder.remove_child(current_room)
		current_room.queue_free()
	current_room = scene.instantiate()
	room_holder.add_child(current_room)
	current_room.exit_triggered.connect(_on_exit_triggered)
	player.global_position = current_room.get_entry_position(entry)

func _on_exit_triggered(path: String, entry: StringName) -> void:
	change_room.call_deferred(load(path) as PackedScene, entry)
