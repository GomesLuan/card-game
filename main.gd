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
@onready var hud_layer: CanvasLayer = $HudLayer
@onready var hp_label: Label = $HudLayer/HpLabel
@onready var prompt_label: Label = $HudLayer/PromptLabel
@onready var toast_label: Label = $HudLayer/ToastLabel
@onready var combat_layer: CanvasLayer = $CombatLayer
@onready var inventory_menu: InventoryMenu = $MenuLayer/InventoryMenu

var current_cell: Vector2i
var current_room: Node2D
var in_combat := false
var in_menu := false
var _combat_enemy: OverworldEnemy
var _active_interactable: Interactable
var _toast_tween: Tween
var _quiet_until := 0  

func _ready() -> void:
	_quiet_until = Time.get_ticks_msec() + 500
	toast_label.hide()
	GameState.item_added.connect(_on_item_added)
	inventory_menu.close_requested.connect(_close_menu)
	_update_hud()
	if GameState.has_save_point:
		current_cell = GameState.save_cell
		_load_room(world_map.get_room(current_cell), GameState.save_position)
	else:
		current_cell = start_cell
		_load_room(world_map.get_room(start_cell), start_position)

func _physics_process(_delta: float) -> void:
	if in_combat or in_menu:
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

func _unhandled_input(event: InputEvent) -> void:
	if in_combat or in_menu:
		return
	if event.is_action_pressed("open_menu"):
		_open_menu()
		return
	if not is_instance_valid(_active_interactable):
		return
	if event.is_action_pressed("interact") and _active_interactable.can_interact():
		_active_interactable.interact()
		_refresh_prompt()

# --- Salas ---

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
	_active_interactable = null
	prompt_label.hide()
	if current_room:
		room_holder.remove_child(current_room)
		current_room.queue_free()
	current_room = scene.instantiate()
	room_holder.add_child(current_room)
	player.global_position = player_pos
	for enemy in get_tree().get_nodes_in_group("overworld_enemies"):
		enemy.combat_requested.connect(_on_combat_requested)
	for interactable in get_tree().get_nodes_in_group("interactables"):
		interactable.player_entered.connect(_on_interactable_entered)
		interactable.player_exited.connect(_on_interactable_exited)
		if interactable is SavePoint:
			interactable.stepped_on.connect(_on_save_point_stepped)
			interactable.rest_requested.connect(_rest)

# --- Interagíveis ---

func _on_interactable_entered(interactable: Interactable) -> void:
	_active_interactable = interactable
	_refresh_prompt()

func _on_interactable_exited(interactable: Interactable) -> void:
	if _active_interactable == interactable:
		_active_interactable = null
		_refresh_prompt()

func _refresh_prompt() -> void:
	var available := is_instance_valid(_active_interactable) and _active_interactable.can_interact()
	prompt_label.visible = available
	if available:
		prompt_label.text = _active_interactable.prompt_text

func _on_item_added(item: ItemData) -> void:
	_update_hud()
	_show_toast("Obteve: %s" % item.item_name)

# --- Save points ---

func _on_save_point_stepped(save_point: SavePoint) -> void:
	GameState.set_save_point(current_cell, save_point.global_position)
	GameState.save_game()  # save automático ao pisar
	if Time.get_ticks_msec() > _quiet_until:
		_show_toast("Jogo salvo")

func _rest() -> void:
	GameState.rest()
	GameState.save_game()  # descansar também salva
	_quiet_until = Time.get_ticks_msec() + 500
	_update_hud()
	# recarregar a sala faz os inimigos derrotados reaparecerem
	_load_room(world_map.get_room(current_cell), player.global_position)
	_show_toast("Você descansou. Os inimigos retornaram.")

# --- Combate ---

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
		GameState.mark_defeated(_combat_enemy.enemy_id, not _combat_enemy.respawns)
		_combat_enemy.queue_free()
		_combat_enemy = null
		_update_hud()
		_set_exploration_active(true)
		in_combat = false
	else:
		GameState.load_last_save()
		get_tree().reload_current_scene()

func _set_exploration_active(active: bool) -> void:
	world.process_mode = Node.PROCESS_MODE_INHERIT if active else Node.PROCESS_MODE_DISABLED
	world.visible = active
	hud_layer.visible = active

# --- Menu ---

func _open_menu() -> void:
	in_menu = true
	world.process_mode = Node.PROCESS_MODE_DISABLED  # congela o mundo, mas deixa visível
	hud_layer.visible = false
	inventory_menu.open()

func _close_menu() -> void:
	inventory_menu.hide()
	in_menu = false
	world.process_mode = Node.PROCESS_MODE_INHERIT
	hud_layer.visible = true
	_update_hud()

# --- HUD ---

func _update_hud() -> void:
	hp_label.text = "HP: %d/%d   Itens: %d" % [GameState.hp, GameState.max_hp, GameState.inventory.size()]

func _show_toast(text: String) -> void:
	toast_label.text = text
	toast_label.modulate.a = 1.0
	toast_label.show()
	if _toast_tween:
		_toast_tween.kill()
	_toast_tween = create_tween()
	_toast_tween.tween_interval(1.5)
	_toast_tween.tween_property(toast_label, "modulate:a", 0.0, 0.5)
