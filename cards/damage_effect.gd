class_name DamageEffect
extends Effect

@export var amount: int = 0

func apply(_source: Combatant, target: Combatant) -> void:
	target.take_damage(amount)

func get_description() -> String:
	return "Causa %d de dano" % amount
