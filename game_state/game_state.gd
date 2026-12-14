extends Node

signal item_added(item: ItemData)

const SAVE_PATH := "user://save.json"
const SAVE_VERSION := 1

@export var starting_deck: Array[CardData] = []
@export var max_hp: int = 50
@export var base_stats := StatBlock.new()

var hp: int
var deck: Array[CardData] = []
var inventory: Array[ItemData] = []
var defeated_enemies: Dictionary = {}  # id -> permanente (true) ou não (false)
var flags: Dictionary = {}             # fatos permanentes: baú aberto, item coletado...
var has_save_point := false
var save_cell := Vector2i.ZERO
var save_position := Vector2.ZERO
var equipped: Dictionary = {}

func _ready() -> void:
	if not load_game():
		new_game()

func new_game() -> void:
	hp = max_hp
	deck = starting_deck.duplicate()
	defeated_enemies.clear()
	flags.clear()
	inventory.clear()
	equipped.clear()
	has_save_point = false

func mark_defeated(id: String, permanent := false) -> void:
	defeated_enemies[id] = permanent

func is_defeated(id: String) -> bool:
	return defeated_enemies.has(id)

func set_flag(id: String) -> void:
	flags[id] = true

func has_flag(id: String) -> bool:
	return flags.has(id)
	
func add_item(item: ItemData) -> void:
	if item.resource_path.is_empty() or item.resource_path.contains("::"):
		push_error("O item '%s' precisa ser um arquivo .tres salvo, não embutido na cena." % item.item_name)
	inventory.append(item)
	item_added.emit(item)

func has_item(item: ItemData) -> bool:
	return inventory.has(item)
	
func equip(item: EquipmentData) -> void:
	equipped[item.slot] = item  

func unequip(slot: EquipmentData.Slot) -> void:
	equipped.erase(slot)

func is_equipped(item: ItemData) -> bool:
	var equipment := item as EquipmentData
	return equipment != null and equipped.get(equipment.slot) == equipment

func get_equipment_bonus(stat: StatBlock.Type) -> int:
	var total := 0
	for slot in equipped:
		total += equipped[slot].get_bonus(stat)
	return total

func get_total_stat(stat: StatBlock.Type) -> int:
	return base_stats.get_value(stat) + get_equipment_bonus(stat)

func make_id(node: Node) -> String:
	var root: Node = node.owner if node.owner != null else node
	return "%s:%s" % [root.scene_file_path, root.get_path_to(node)]

func set_save_point(cell: Vector2i, pos: Vector2) -> void:
	has_save_point = true
	save_cell = cell
	save_position = pos

# Descansar: vida cheia e inimigos de volta (exceto os permanentes)
func rest() -> void:
	hp = max_hp
	for id in defeated_enemies.keys():
		if not defeated_enemies[id]:
			defeated_enemies.erase(id)

func load_last_save() -> void:
	if not load_game():
		new_game()

func save_game() -> void:
	var equipped_paths := {}
	for slot in equipped:
		equipped_paths[str(slot)] = equipped[slot].resource_path
	var data := {
		"version": SAVE_VERSION,
		"hp": hp,
		"deck": deck.map(func(card: CardData) -> String: return card.resource_path),
		"defeated_enemies": defeated_enemies,
		"equipped": equipped_paths,
		"flags": flags.keys(),
		"inventory": inventory.map(func(item: ItemData) -> String: return item.resource_path),
		"save_cell": [save_cell.x, save_cell.y],
		"save_position": [save_position.x, save_position.y],
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("Falha ao salvar: %s" % error_string(FileAccess.get_open_error()))
		return
	file.store_string(JSON.stringify(data, "\t"))

func load_game() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return false
	var data: Variant = JSON.parse_string(file.get_as_text())
	if typeof(data) != TYPE_DICTIONARY:
		push_error("Save inválido; começando um jogo novo.")
		return false
	new_game()
	hp = int(data.get("hp", max_hp))
	deck.clear()
	for path in data.get("deck", []):
		var card := load(path) as CardData
		if card != null:
			deck.append(card)
	if deck.is_empty():
		deck = starting_deck.duplicate()
	for path in data.get("inventory", []):
		var item := load(path) as ItemData
		if item != null:
			inventory.append(item)
	var equipped_paths: Dictionary = data.get("equipped", {})
	for slot_key in equipped_paths:
		var equipment := load(equipped_paths[slot_key]) as EquipmentData
		if equipment != null:
			equipped[equipment.slot] = equipment
	defeated_enemies = data.get("defeated_enemies", {})
	for id in data.get("flags", []):
		flags[id] = true
	var cell: Array = data.get("save_cell", [0, 0])
	var pos: Array = data.get("save_position", [0, 0])
	set_save_point(Vector2i(int(cell[0]), int(cell[1])), Vector2(pos[0], pos[1]))
	return true
