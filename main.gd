extends Node2D

const ROOM_SIZE := Vector2(320, 176)
const ENTER_OFFSET := 8.0  # quantos px para dentro da sala nova o jogador aparece

@export var world_map: WorldMap
@export var start_cell := Vector2i.ZERO
@export var start_position := Vector2(160, 88)

@onready var player: CharacterBody2D = $Player
@onready var room_holder: Node2D = $RoomHolder

var current_cell: Vector2i
var current_room: Node2D

func _ready() -> void:
	current_cell = start_cell
	_load_room(world_map.get_room(start_cell), start_position)

func _physics_process(_delta: float) -> void:
	var p := player.global_position
	var dir := Vector2i.ZERO
	if p.x > ROOM_SIZE.x:
		dir = Vector2i.RIGHT
	elif p.x < 0.0:
		dir = Vector2i.LEFT
	elif p.y > ROOM_SIZE.y:
		dir = Vector2i.DOWN
	elif p.y < 0.0:
		dir = Vector2i.UP
	if dir != Vector2i.ZERO:
		_try_change_room(dir)

func _try_change_room(dir: Vector2i) -> void:
	var next_scene := world_map.get_room(current_cell + dir)
	if next_scene == null:
		# não existe sala nesse lado: mantém o jogador dentro dos limites
		player.global_position = player.global_position.clamp(Vector2.ZERO, ROOM_SIZE)
		return

	# só o eixo da travessia muda; o outro é preservado
	var new_pos := player.global_position
	if dir.x != 0:
		new_pos.x = ENTER_OFFSET if dir.x > 0 else ROOM_SIZE.x - ENTER_OFFSET
	else:
		new_pos.y = ENTER_OFFSET if dir.y > 0 else ROOM_SIZE.y - ENTER_OFFSET

	current_cell += dir
	_load_room(next_scene, new_pos)

func _load_room(scene: PackedScene, player_pos: Vector2) -> void:
	assert(scene != null, "Não há sala na célula %s do WorldMap." % current_cell)
	if current_room:
		room_holder.remove_child(current_room)
		current_room.queue_free()
	current_room = scene.instantiate()
	room_holder.add_child(current_room)
	player.global_position = player_pos
