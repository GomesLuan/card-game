class_name Combatant
extends RefCounted

var max_hp: int
var hp: int
var block := 0
var statuses: Dictionary = {}  
var _fresh: Array = []         

func _init(p_max_hp: int = 1) -> void:
	max_hp = p_max_hp
	hp = p_max_hp

func take_damage(amount: int) -> void:
	var absorbed := mini(block, amount)
	block -= absorbed
	lose_hp(amount - absorbed)

func lose_hp(amount: int) -> void:
	hp = maxi(0, hp - amount)

func add_block(amount: int) -> void:
	block += amount

func is_dead() -> bool:
	return hp <= 0

func add_status(type: Status.Type, stacks: int) -> void:
	statuses[type] = get_stacks(type) + stacks
	if statuses[type] == 0:
		statuses.erase(type)
	if not _fresh.has(type):
		_fresh.append(type)

func get_stacks(type: Status.Type) -> int:
	return statuses.get(type, 0)

func clear_fresh() -> void:
	_fresh.clear()

func tick_statuses() -> void:
	for type in statuses.keys():
		if Status.decays(type) and not _fresh.has(type):
			statuses[type] -= 1
			if statuses[type] <= 0:
				statuses.erase(type)
	_fresh.clear()

func get_damage_against(base: int, target: Combatant) -> int:
	var damage := float(base + get_stacks(Status.Type.STRENGTH))
	if get_stacks(Status.Type.WEAK) > 0:
		damage *= 0.75
	if target.get_stacks(Status.Type.VULNERABLE) > 0:
		damage *= 1.5
	return maxi(0, floori(damage))

func get_status_text() -> String:
	var parts := PackedStringArray()
	for type in statuses:
		parts.append("%s %d" % [Status.NAMES[type], statuses[type]])
	return ", ".join(parts)
