class_name WorldMap
extends Resource

@export var rooms: Array[RoomEntry] = []

var _index: Dictionary = {}

func get_room(cell: Vector2i) -> PackedScene:
	if _index.is_empty():
		for entry in rooms:
			_index[entry.cell] = entry.scene
	return _index.get(cell, null)
