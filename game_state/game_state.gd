extends Node

@export var starting_deck: Array[CardData] = []
@export var max_hp: int = 50

var hp: int
var deck: Array[CardData] = []
var defeated_enemies: Dictionary = {}  # id do inimigo -> true

func _ready() -> void:
	new_game()

func new_game() -> void:
	hp = max_hp
	deck = starting_deck.duplicate()
	defeated_enemies.clear()

func mark_defeated(id: String) -> void:
	defeated_enemies[id] = true

func is_defeated(id: String) -> bool:
	return defeated_enemies.has(id)

func respawn_enemies() -> void:  # será usada pela fogueira
	defeated_enemies.clear()
