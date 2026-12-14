class_name StatBlock
extends Resource

enum Type { STRENGTH, DEFENSE, DEXTERITY, MAGIC, VIGOR }

const NAMES := ["Força", "Defesa", "Destreza", "Magia", "Vigor"]

@export var strength := 0
@export var defense := 0
@export var dexterity := 0
@export var magic := 0
@export var vigor := 0

func get_value(type: Type) -> int:
	match type:
		Type.STRENGTH: return strength
		Type.DEFENSE: return defense
		Type.DEXTERITY: return dexterity
		Type.MAGIC: return magic
		Type.VIGOR: return vigor
	return 0
