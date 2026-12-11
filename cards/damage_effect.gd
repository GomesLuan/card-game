class_name DamageEffect
extends Effect

@export var amount: int = 0

func apply(source: Combatant, target: Combatant) -> void:
	target.take_damage(source.get_damage_against(amount, target))

func get_description() -> String:
	return "Causa %d de dano" % amount
