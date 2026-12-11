class_name CardData
extends Resource

enum Type { ATTACK, DEFENSE, SKILL }

@export var card_name: String = ""
@export var cost: int = 1
@export var type: Type = Type.ATTACK
@export var effects: Array[Effect] = []

func get_description() -> String:
	return Effect.describe(effects)
