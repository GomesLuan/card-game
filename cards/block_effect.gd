class_name BlockEffect
extends Effect

@export var amount: int = 0

func apply(source: Combatant, _target: Combatant) -> void:
	source.add_block(amount)

func get_description() -> String:
	return "Ganha %d de bloqueio" % amount
