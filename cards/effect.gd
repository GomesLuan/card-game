class_name Effect
extends Resource

func apply(_source: Combatant, _target: Combatant) -> void:
	pass

func get_description() -> String:
	return ""

static func describe(effects: Array[Effect], separator := "\n") -> String:
	var lines := PackedStringArray()
	for effect in effects:
		lines.append(effect.get_description())
	return separator.join(lines)
