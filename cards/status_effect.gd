class_name StatusEffect
extends Effect

@export var status: Status.Type = Status.Type.VULNERABLE
@export var stacks: int = 1
@export var on_self: bool = false

func apply(source: Combatant, target: Combatant) -> void:
	var recipient := source if on_self else target
	recipient.add_status(status, stacks)

func get_description() -> String:
	var verb := "Ganha" if on_self else "Aplica"
	return "%s %d %s" % [verb, stacks, Status.NAMES[status]]
