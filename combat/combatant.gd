class_name Combatant
extends RefCounted

var max_hp: int
var hp: int
var block := 0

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
