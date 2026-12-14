@tool
extends Interactable

@export var item: ItemData

var pickup_id: String
var _collected := false

func _init() -> void:
	prompt_text = "[E] Pegar"

func _ready() -> void:
	super()
	if Engine.is_editor_hint():
		return
	pickup_id = GameState.make_id(self)
	if GameState.has_flag(pickup_id):
		queue_free()

func can_interact() -> bool:
	return not _collected

func interact() -> void:
	if _collected:
		return
	_collected = true
	GameState.set_flag(pickup_id)
	if item != null:
		GameState.add_item(item)
	queue_free()

func _draw() -> void:
	draw_circle(Vector2.ZERO, 5.0, Color.DEEP_SKY_BLUE)
