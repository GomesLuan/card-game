class_name EnemyAction
extends Resource

@export var action_name: String = ""
@export var effects: Array[Effect] = []

func get_description() -> String:
	return Effect.describe(effects, " + ")
