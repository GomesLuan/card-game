@tool
class_name Chest
extends Interactable

@export var item: ItemData

var chest_id: String
var is_open := false:
	set(value):
		is_open = value
		queue_redraw()

func _init() -> void:
	prompt_text = "[E] Abrir"

func _ready() -> void:
	super()
	if Engine.is_editor_hint():
		return
	chest_id = GameState.make_id(self)
	is_open = GameState.has_flag(chest_id)

func can_interact() -> bool:
	return not is_open

func interact() -> void:
	if is_open:
		return
	is_open = true
	GameState.set_flag(chest_id)
	if item != null:
		GameState.add_item(item)

func _draw() -> void:
	draw_rect(Rect2(-7, -5, 14, 10), Color.DIM_GRAY if is_open else Color.SADDLE_BROWN)
