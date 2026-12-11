class_name Status
extends RefCounted

enum Type { STRENGTH, VULNERABLE, WEAK }

const NAMES := ["Força", "Vulnerável", "Fraqueza"]

static func decays(type: Type) -> bool:
	return type != Type.STRENGTH
