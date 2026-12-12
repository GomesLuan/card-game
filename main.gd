extends Node2D

const ROOM_SIZE := Vector2(320, 176)
const ENTER_OFFSET := 8.0

@export var world_map: WorldMap
@export var combat_scene: PackedScene
@export var start_cell := Vector2i.ZERO
@export var start_position := Vector2(160, 88)

@onready var world: Node2D = $World
@onready var player: CharacterBody2D = $World/Player
@onready var room_holder: Node2D = $World/RoomHolder
@onready var combat_layer: CanvasLayer = $CombatLayer

var current_cell: Vector2i
var current_room: Node2D
var in_combat := false
var _combat_enemy: OverworldEnemy

func _ready() -> void:
	current_cell = start_cell
	_load_room(world_map.get_room(start_cell), start_position)

func _physics_process(_delta: float) -> void:
	if in_combat:
		return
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
		player.global_position = player.global_position.clamp(Vector2.ZERO, ROOM_SIZE)
		return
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
	for enemy in get_tree().get_nodes_in_group("overworld_enemies"):
		enemy.combat_requested.connect(_on_combat_requested)

func _on_combat_requested(enemy: OverworldEnemy) -> void:
	if in_combat:
		return
	in_combat = true
	_combat_enemy = enemy
	_start_combat.call_deferred()  # deferred: estamos dentro de um callback de física

func _start_combat() -> void:
	_set_exploration_active(false)
	var combat_ui := combat_scene.instantiate() as CombatUI
	combat_layer.add_child(combat_ui)
	combat_ui.combat_finished.connect(_on_combat_finished.bind(combat_ui))
	combat_ui.begin(GameState.deck, _combat_enemy.enemy_data, GameState.hp, GameState.max_hp)

func _on_combat_finished(won: bool, remaining_hp: int, combat_ui: CombatUI) -> void:
	combat_ui.queue_free()
	if won:
		GameState.hp = remaining_hp
		GameState.mark_defeated(_combat_enemy.enemy_id)
		_combat_enemy.queue_free()
		_combat_enemy = null
		_set_exploration_active(true)
		in_combat = false
	else:
		# provisório, até existir fogueira: recomeça tudo
		GameState.new_game()
		get_tree().reload_current_scene()

func _set_exploration_active(active: bool) -> void:
	world.process_mode = Node.PROCESS_MODE_INHERIT if active else Node.PROCESS_MODE_DISABLED
	world.visible = active
