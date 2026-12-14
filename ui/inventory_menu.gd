class_name InventoryMenu
extends Control

signal close_requested

@onready var tabs: TabContainer = %Tabs
@onready var slot_grid: GridContainer = %SlotGrid
@onready var stats_label: RichTextLabel = %StatsLabel
@onready var search_edit: LineEdit = %SearchEdit
@onready var filter_bar: HBoxContainer = %FilterBar
@onready var item_list: ItemList = %ItemList
@onready var detail_label: RichTextLabel = %DetailLabel
@onready var action_button: Button = %ActionButton

var _slot_buttons: Dictionary = {}  # EquipmentData.Slot -> Button
var _listed: Array[ItemData] = []   # itens na ordem em que aparecem na lista
var _selected: ItemData
var _filter := -1                   # -1 = todas as categorias

func _ready() -> void:
	tabs.set_tab_title(0, "Inventário")
	tabs.set_tab_title(1, "Montagem de deck")
	_build_slots()
	_build_filters()
	search_edit.text_changed.connect(func(_text): _refresh_list())
	item_list.item_selected.connect(_on_list_item_selected)
	action_button.pressed.connect(_on_action_pressed)
	hide()

func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("open_menu") or event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close_requested.emit()

func open() -> void:
	show()
	tabs.current_tab = 0
	_selected = null
	_refresh_all()
	item_list.grab_focus()

# --- Construção dos controles dinâmicos ---

func _build_slots() -> void:
	for slot in EquipmentData.Slot.values():
		var button := Button.new()
		button.custom_minimum_size = Vector2(180, 56)
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.pressed.connect(_on_slot_pressed.bind(slot))
		slot_grid.add_child(button)
		_slot_buttons[slot] = button

func _build_filters() -> void:
	var group := ButtonGroup.new()
	var labels := ["Todos"]
	for category_name in ItemData.CATEGORY_NAMES:
		labels.append(category_name)
	for i in labels.size():
		var button := Button.new()
		button.text = labels[i]
		button.toggle_mode = true
		button.button_group = group
		button.button_pressed = (i == 0)
		button.pressed.connect(_on_filter_pressed.bind(i - 1))
		filter_bar.add_child(button)

# --- Atualização da tela ---

func _refresh_all() -> void:
	_refresh_slots()
	_refresh_stats()
	_refresh_list()
	_refresh_details()

func _refresh_slots() -> void:
	for slot in _slot_buttons:
		var item: EquipmentData = GameState.equipped.get(slot)
		var button: Button = _slot_buttons[slot]
		button.text = "%s\n%s" % [EquipmentData.SLOT_NAMES[slot], item.item_name if item else "—"]

func _refresh_stats() -> void:
	var lines := PackedStringArray()
	lines.append("Vida: %d/%d" % [GameState.hp, GameState.max_hp])
	lines.append("")
	for type in StatBlock.Type.values():
		var bonus := GameState.get_equipment_bonus(type)
		var line := "%s: [color=white]%d[/color]" % [StatBlock.NAMES[type], GameState.get_total_stat(type)]
		if bonus > 0:
			line += " [color=green](+%d)[/color]" % bonus
		elif bonus < 0:
			line += " [color=red](%d)[/color]" % bonus
		lines.append(line)
	stats_label.text = "\n".join(lines)

func _refresh_list() -> void:
	item_list.clear()
	_listed.clear()
	var query := search_edit.text.strip_edges().to_lower()
	# do mais recente para o mais antigo
	for i in range(GameState.inventory.size() - 1, -1, -1):
		var item := GameState.inventory[i]
		if _filter >= 0 and item.category != _filter:
			continue
		if not query.is_empty() and not item.item_name.to_lower().contains(query):
			continue
		var label := item.item_name
		if GameState.is_equipped(item):
			label += "  (equipado)"
		item_list.add_item(label)
		_listed.append(item)
	_sync_list_selection()

func _refresh_details() -> void:
	if _selected == null:
		detail_label.text = "[color=gray]Selecione um item.[/color]"
		action_button.hide()
		return
	var equipment := _selected as EquipmentData
	var text := "[b]%s[/b]\n[color=gray]%s" % [_selected.item_name, ItemData.CATEGORY_NAMES[_selected.category]]
	if equipment != null:
		text += " · %s" % EquipmentData.SLOT_NAMES[equipment.slot]
	text += "[/color]\n\n%s" % _selected.description
	if equipment != null:
		var bonuses := _bonus_text(equipment)
		if not bonuses.is_empty():
			text += "\n\n" + bonuses
	detail_label.text = text
	action_button.visible = equipment != null
	if equipment != null:
		action_button.text = "Desequipar" if GameState.is_equipped(equipment) else "Equipar"

func _bonus_text(equipment: EquipmentData) -> String:
	var parts := PackedStringArray()
	for type in StatBlock.Type.values():
		var value := equipment.get_bonus(type)
		if value != 0:
			parts.append("%s %+d" % [StatBlock.NAMES[type], value])
	if parts.is_empty():
		return ""
	return "[color=green]%s[/color]" % ", ".join(parts)

# mantém a linha destacada da lista coerente com o item selecionado
func _sync_list_selection() -> void:
	var index := -1
	if _selected != null:
		index = _listed.find(_selected)
	if index >= 0:
		item_list.select(index)
		item_list.ensure_current_is_visible()
	else:
		item_list.deselect_all()

# --- Reações do jogador ---

func _on_list_item_selected(index: int) -> void:
	_selected = _listed[index]
	_refresh_details()

func _on_slot_pressed(slot: int) -> void:
	var item: EquipmentData = GameState.equipped.get(slot)
	if item == null:
		return
	_selected = item
	_sync_list_selection()
	_refresh_details()

func _on_filter_pressed(category: int) -> void:
	_filter = category
	_refresh_list()

func _on_action_pressed() -> void:
	var equipment := _selected as EquipmentData
	if equipment == null:
		return
	if GameState.is_equipped(equipment):
		GameState.unequip(equipment.slot)
	else:
		GameState.equip(equipment)
	_refresh_all()
